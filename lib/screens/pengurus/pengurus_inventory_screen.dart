import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/item_model.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class PengurusInventoryScreen extends StatelessWidget {
  const PengurusInventoryScreen({super.key});

  Future<void> _showItemForm(BuildContext context, {ItemModel? existing}) async {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    final totalCtrl =
        TextEditingController(text: (existing?.total ?? 10).toString());
    final maxCtrl =
        TextEditingController(text: (existing?.maxPerLoan ?? 5).toString());
    final lokasiCtrl =
        TextEditingController(text: existing?.lokasi ?? 'Gudang Balai RT 04');
    final deskCtrl = TextEditingController(text: existing?.deskripsi ?? '');

    String kategori = existing?.kategori ?? 'Perlengkapan';
    String kondisi = existing?.kondisi ?? 'Baik';
    String art = existing?.art ?? 'chair';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Tambah Inventaris' : 'Ubah Inventaris',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Barang'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: kategori,
                        decoration:
                            const InputDecoration(labelText: 'Kategori'),
                        items: const ['Kursi', 'Meja', 'Perlengkapan']
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) =>
                            setModalState(() => kategori = v ?? kategori),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: kondisi,
                        decoration: const InputDecoration(labelText: 'Kondisi'),
                        items: const ['Baik', 'Dalam Perbaikan']
                            .map((e) =>
                                DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) =>
                            setModalState(() => kondisi = v ?? kondisi),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: totalCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Total Stok'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Maks/Pinjam'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: lokasiCtrl,
                  decoration: const InputDecoration(labelText: 'Lokasi'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskCtrl,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    if (namaCtrl.text.trim().isEmpty) return;
                    final total = int.tryParse(totalCtrl.text) ?? 1;
                    final maxLoan = int.tryParse(maxCtrl.text) ?? 1;
                    final state = context.read<AppState>();
                    if (existing == null) {
                      await state.addItem(
                        nama: namaCtrl.text,
                        kategori: kategori,
                        total: total,
                        kondisi: kondisi,
                        lokasi: lokasiCtrl.text,
                        maxPerLoan: maxLoan,
                        deskripsi: deskCtrl.text,
                        art: art,
                      );
                    } else {
                      await state.updateItem(
                        existing.copyWith(
                          nama: namaCtrl.text,
                          kategori: kategori,
                          total: total,
                          kondisi: kondisi,
                          lokasi: lokasiCtrl.text,
                          maxPerLoan: maxLoan,
                          deskripsi: deskCtrl.text,
                        ),
                      );
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(existing == null ? 'Simpan Barang' : 'Perbarui'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Inventaris')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemForm(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Barang'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: state.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = state.items[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.nama,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusBadge(status: item.statusLabel),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${item.kategori} • Tersedia ${item.tersedia}/${item.total} • ${item.lokasi}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (val) async {
                  if (val == 'edit') {
                    await _showItemForm(context, existing: item);
                  } else if (val == 'delete') {
                    await state.deleteItem(item.id);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
