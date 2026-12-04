import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'detail_pinjaman.dart';

class MenuPinjaman extends StatefulWidget {
  final String userId;
  final bool isPengelola;
  const MenuPinjaman({super.key, this.userId = '', this.isPengelola = false});

  @override
  State<MenuPinjaman> createState() => _MenuPinjamanState();
}

class _MenuPinjamanState extends State<MenuPinjaman> {
  String _searchQuery = '';
  String _selectedFilter = 'Semua';
  final List<String> _filters = [
    'Semua',
    'Perlu Disetujui',
    'Disetujui',
    'Ditolak',
    'Selesai',
    'Dibatalkan',
  ];
  late final Stream<QuerySnapshot> _loansStream;

  @override
  void initState() {
    super.initState();
    final loansCollection = FirebaseFirestore.instance.collection('loans');
    _loansStream = widget.isPengelola
        ? loansCollection.orderBy('createdAt', descending: true).snapshots()
        : loansCollection.where('userId', isEqualTo: widget.userId).snapshots();
  }

  bool _matchStatus(String status) {
    if (_selectedFilter == 'Semua') return true;
    if (_selectedFilter == 'Perlu Disetujui') return status == 'Menunggu';
    if (_selectedFilter == 'Disetujui') return status == 'Aktif';
    return status == _selectedFilter;
  }

  Color _statusColor(String label) {
    if (label == 'Perlu Disetujui' || label == 'Menunggu') return Colors.orange;
    if (label == 'Disetujui' || label == 'Aktif') return AppTheme.primaryGreen;
    if (label == 'Ditolak') return Colors.red;
    if (label == 'Dibatalkan') return Colors.grey;
    if (label == 'Selesai') return Colors.blue;
    return AppTheme.primaryGreen;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Pinjaman',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Ketuk kartu untuk melihat detail & aksi.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 12),

            // Pencarian nama peminjam atau barang
            TextField(
              onChanged: (val) =>
                  setState(() => _searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Cari nama peminjam atau barang...',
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

            // Filter status peminjaman
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  final color = _statusColor(filter);
                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    selectedColor: color,
                    backgroundColor: color.withValues(alpha: 0.1),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : color,
                    ),
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _loansStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('Belum ada pengajuan pinjaman.'),
                    );
                  }

                  final docs = [...snapshot.data!.docs];
                  if (!widget.isPengelola) {
                    // Urutkan di klien agar tidak perlu composite index.
                    docs.sort((a, b) {
                      final aTime =
                          (a.data() as Map<String, dynamic>)['createdAt'];
                      final bTime =
                          (b.data() as Map<String, dynamic>)['createdAt'];
                      if (aTime is Timestamp && bTime is Timestamp) {
                        return bTime.compareTo(aTime);
                      }
                      return 0;
                    });
                  }

                  final filteredDocs = docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final itemName = (data['itemName'] ?? '')
                        .toString()
                        .toLowerCase();
                    final borrower = (data['borrowerName'] ?? '')
                        .toString()
                        .toLowerCase();
                    final status = (data['status'] ?? 'Menunggu').toString();
                    final matchText =
                        itemName.contains(_searchQuery) ||
                        borrower.contains(_searchQuery);
                    return matchText && _matchStatus(status);
                  }).toList();

                  if (filteredDocs.isEmpty) {
                    return const Center(
                      child: Text('Pinjaman tidak ditemukan.'),
                    );
                  }

                  return ListView.separated(
                    itemCount: filteredDocs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final doc = filteredDocs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final status = data['status'] ?? 'Menunggu';
                      final qty = (data['qty'] ?? 1) as int;

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailPinjamanScreen(
                              loanId: doc.id,
                              data: data,
                              isPengelola: widget.isPengelola,
                            ),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$qty ${data['itemName'] ?? '-'}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _statusColor(status)
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        color: _statusColor(status),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Peminjam: ${data['borrowerName'] ?? '-'} • ${data['note'] ?? ''}',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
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
