import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class KatalogScreen extends StatefulWidget {
  final bool isPengelola;
  final String userName;
  const KatalogScreen({
    super.key,
    this.isPengelola = false,
    this.userName = 'Warga',
  });

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  final List<String> _categories = ['Semua', 'Kursi', 'Meja', 'Perlengkapan'];

  Future<Uint8List?> _pickItemImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );
    if (picked == null) return null;
    return picked.readAsBytes();
  }

  // Foto disimpan langsung di dokumen Firestore sebagai base64.
  // Ukuran dibatasi agar tidak melewati batas 1 MB per dokumen Firestore.
  String? _encodeItemImage(Uint8List bytes) {
    final encoded = base64Encode(bytes);
    if (encoded.length > 700 * 1024) return null;
    return encoded;
  }

  Uint8List? _decodeItemImage(Object? value) {
    if (value is! String || value.isEmpty) return null;
    try {
      return base64Decode(value);
    } catch (_) {
      return null;
    }
  }

  Widget _imagePickerBox({
    required Uint8List? pickedBytes,
    required Uint8List? existingBytes,
    required VoidCallback onPick,
  }) {
    final shownBytes = pickedBytes ?? existingBytes;
    Widget preview;
    if (shownBytes != null) {
      preview = Image.memory(
        shownBytes,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    } else {
      preview = const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: 32,
              color: AppTheme.primaryGreen,
            ),
            SizedBox(height: 6),
            Text(
              'Ketuk untuk pilih foto',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: onPick,
      child: Container(
        height: 140,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            preview,
            if (shownBytes != null)
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  margin: const EdgeInsets.all(6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Ganti foto',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Fungsi opsional: mengisi 4 barang contoh ke Firestore dalam 1 klik
  Future<void> _showAddItemDialog() async {
    final nameCtrl = TextEditingController();
    final totalCtrl = TextEditingController();
    String selectedCat = 'Kursi';
    Uint8List? pickedBytes;
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Barang RT'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _imagePickerBox(
                  pickedBytes: pickedBytes,
                  existingBytes: null,
                  onPick: () async {
                    final bytes = await _pickItemImage();
                    if (bytes != null) {
                      setDialogState(() => pickedBytes = bytes);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Barang (mis. Terpal)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const [
                    DropdownMenuItem(value: 'Kursi', child: Text('Kursi')),
                    DropdownMenuItem(value: 'Meja', child: Text('Meja')),
                    DropdownMenuItem(
                      value: 'Perlengkapan',
                      child: Text('Perlengkapan'),
                    ),
                  ],
                  onChanged: (val) => selectedCat = val ?? 'Kursi',
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: totalCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah Unit'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      final name = nameCtrl.text.trim();
                      final total = int.tryParse(totalCtrl.text) ?? 0;
                      if (name.isEmpty || total <= 0) return;

                      setDialogState(() => isSaving = true);

                      var imageBase64 = '';
                      if (pickedBytes != null) {
                        final encoded = _encodeItemImage(pickedBytes!);
                        if (encoded == null) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Foto terlalu besar. Pilih foto lain yang lebih kecil.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        imageBase64 = encoded;
                      }

                      try {
                        final docRef = FirebaseFirestore.instance
                            .collection('items')
                            .doc();

                        await docRef.set({
                          'name': name,
                          'category': selectedCat,
                          'available': total,
                          'total': total,
                          'imageBase64': imageBase64,
                        });

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$name berhasil ditambahkan!'),
                              backgroundColor: AppTheme.primaryGreen,
                            ),
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text('Gagal menyimpan barang/foto: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBorrowDialog(
    String itemId,
    String itemName,
    int maxQty,
  ) async {
    final borrowerCtrl = TextEditingController(text: widget.userName);
    final qtyCtrl = TextEditingController(text: '1');
    final noteCtrl = TextEditingController();
    DateTime borrowDate = DateTime.now();
    DateTime returnDate = DateTime.now().add(const Duration(days: 3));

    String fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Pinjam $itemName'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: borrowerCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Peminjam'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah (maks $maxQty)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Keperluan (mis. Kerja bakti)',
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Tanggal Pinjam',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  subtitle: Text(
                    fmt(borrowDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(
                    Icons.calendar_today,
                    size: 18,
                    color: AppTheme.primaryGreen,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: borrowDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        borrowDate = picked;
                        if (returnDate.isBefore(borrowDate)) {
                          returnDate = borrowDate;
                        }
                      });
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Jadwal Kembali',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  subtitle: Text(
                    fmt(returnDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(
                    Icons.event_available,
                    size: 18,
                    color: AppTheme.primaryGreen,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: returnDate,
                      firstDate: borrowDate,
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => returnDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final qty = int.tryParse(qtyCtrl.text) ?? 0;
                if (qty <= 0 || qty > maxQty) return;

                await FirebaseFirestore.instance.collection('loans').add({
                  'itemId': itemId,
                  'itemName': itemName,
                  'userId': FirebaseAuth.instance.currentUser?.uid ?? '',
                  'borrowerName': borrowerCtrl.text.trim(),
                  'qty': qty,
                  'note': noteCtrl.text.trim(),
                  'borrowDate': fmt(borrowDate),
                  'returnDate': fmt(returnDate),
                  'status': 'Menunggu',
                  'createdAt': FieldValue.serverTimestamp(),
                });
                await FirebaseFirestore.instance
                    .collection('items')
                    .doc(itemId)
                    .update({'available': FieldValue.increment(-qty)});

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$qty $itemName berhasil diajukan!'),
                      backgroundColor: AppTheme.primaryGreen,
                    ),
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Ajukan'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForCategory(String cat) {
    if (cat == 'Kursi') return Icons.chair_rounded;
    if (cat == 'Meja') return Icons.table_restaurant_rounded;
    return Icons.inventory_2_rounded;
  }

  Future<void> _showEditItemDialog(
    String itemId,
    Map<String, dynamic> data,
  ) async {
    final nameCtrl = TextEditingController(
      text: (data['name'] ?? '').toString(),
    );
    final availCtrl = TextEditingController(
      text: (data['available'] ?? 0).toString(),
    );
    final totalCtrl = TextEditingController(
      text: (data['total'] ?? 0).toString(),
    );
    String selectedCat = (data['category'] ?? 'Kursi').toString();
    if (!['Kursi', 'Meja', 'Perlengkapan'].contains(selectedCat)) {
      selectedCat = 'Perlengkapan';
    }

    final existingImageBase64 = (data['imageBase64'] ?? '').toString();
    final existingImageBytes = _decodeItemImage(existingImageBase64);
    Uint8List? pickedBytes;
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Ubah Data Barang'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _imagePickerBox(
                  pickedBytes: pickedBytes,
                  existingBytes: existingImageBytes,
                  onPick: () async {
                    final bytes = await _pickItemImage();
                    if (bytes != null) {
                      setDialogState(() => pickedBytes = bytes);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Barang'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const [
                    DropdownMenuItem(value: 'Kursi', child: Text('Kursi')),
                    DropdownMenuItem(value: 'Meja', child: Text('Meja')),
                    DropdownMenuItem(
                      value: 'Perlengkapan',
                      child: Text('Perlengkapan'),
                    ),
                  ],
                  onChanged: (val) => selectedCat = val ?? selectedCat,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: availCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Unit Tersedia'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: totalCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total Unit'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      await FirebaseFirestore.instance
                          .collection('items')
                          .doc(itemId)
                          .delete();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Barang dihapus'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      final name = nameCtrl.text.trim();
                      final avail = int.tryParse(availCtrl.text) ?? 0;
                      final total = int.tryParse(totalCtrl.text) ?? 0;
                      if (name.isEmpty ||
                          total <= 0 ||
                          avail < 0 ||
                          avail > total) {
                        return;
                      }

                      setDialogState(() => isSaving = true);

                      var imageBase64 = existingImageBase64;
                      if (pickedBytes != null) {
                        final encoded = _encodeItemImage(pickedBytes!);
                        if (encoded == null) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Foto terlalu besar. Pilih foto lain yang lebih kecil.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        imageBase64 = encoded;
                      }

                      try {
                        await FirebaseFirestore.instance
                            .collection('items')
                            .doc(itemId)
                            .update({
                              'name': name,
                              'category': selectedCat,
                              'available': avail,
                              'total': total,
                              'imageBase64': imageBase64,
                            });
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$name berhasil diperbarui!'),
                              backgroundColor: AppTheme.primaryGreen,
                            ),
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text('Gagal menyimpan foto/barang: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Katalog barang',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Temukan kebutuhan untuk kegiatanmu.',
                      style: TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
                // Tombol tambah barang khusus Pengelola RT
                if (widget.isPengelola)
                  IconButton(
                    tooltip: 'Tambah barang ke katalog',
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: AppTheme.primaryGreen,
                    ),
                    onPressed: _showAddItemDialog,
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Search bar
            TextField(
              onChanged: (val) =>
                  setState(() => _searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Cari kursi, meja, atau perlengkapan',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.black12),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Filter kategori
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryGreen,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textDark,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Daftar barang REALTIME dari Firestore
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('items')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada barang.\nKlik ikon (+) di kanan atas untuk isi contoh.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  // Filter pencarian & kategori
                  final docs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final name = (data['name'] ?? '').toString().toLowerCase();
                    final category = (data['category'] ?? '').toString();
                    final matchSearch = name.contains(_searchQuery);
                    final matchCat =
                        _selectedCategory == 'Semua' ||
                        category == _selectedCategory;
                    return matchSearch && matchCat;
                  }).toList();

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('Tidak ada barang yang cocok.'),
                    );
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.9,
                        ),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final name = data['name'] ?? '-';
                      final category = data['category'] ?? 'Perlengkapan';
                      final available = data['available'] ?? 0;
                      final total = data['total'] ?? 0;
                      final imageBytes = _decodeItemImage(data['imageBase64']);
                      final placeholder = Center(
                        child: Icon(
                          _iconForCategory(category),
                          size: 52,
                          color: AppTheme.primaryGreen,
                        ),
                      );

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => widget.isPengelola
                            ? _showEditItemDialog(docs[index].id, data)
                            : _showBorrowDialog(
                                docs[index].id,
                                name,
                                available,
                              ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: imageBytes != null
                                          ? Image.memory(
                                              imageBytes,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            )
                                          : placeholder,
                                    ),
                                    if (widget.isPengelola)
                                      Align(
                                        alignment: Alignment.topRight,
                                        child: Container(
                                          margin: const EdgeInsets.all(4),
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.white70,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            size: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$available dari $total tersedia',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
