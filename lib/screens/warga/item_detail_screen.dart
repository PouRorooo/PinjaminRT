import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/item_art_widget.dart';
import '../../widgets/status_badge.dart';
import 'loan_request_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final item = context.watch<AppState>().getItemById(itemId);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Barang')),
        body: const Center(child: Text('Barang tidak ditemukan.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Barang')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(
            height: 190,
            child: ItemArtWidget(art: item.art, size: 78),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.kategori,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              StatusBadge(status: item.statusLabel),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.nama,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.deskripsi,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _specRow('Stok Tersedia Saat Ini',
                      '${item.tersedia} dari ${item.total} unit'),
                  const Divider(height: 20),
                  _specRow('Maksimal per Pinjam', '${item.maxPerLoan} unit'),
                  const Divider(height: 20),
                  _specRow('Kondisi Barang', item.kondisi),
                  const Divider(height: 20),
                  _specRow('Lokasi Penyimpanan', item.lokasi),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: item.canBeBorrowed
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoanRequestScreen(itemId: item.id),
                      ),
                    );
                  }
                : null,
            child: Text(
              item.canBeBorrowed
                  ? 'Ajukan Peminjaman'
                  : 'Sedang Tidak Tersedia',
            ),
          ),
        ),
      ),
    );
  }

  Widget _specRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
