import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class DetailPinjamanScreen extends StatelessWidget {
  final String loanId;
  final Map<String, dynamic> data;
  final bool isPengelola;

  const DetailPinjamanScreen({
    super.key,
    required this.loanId,
    required this.data,
    this.isPengelola = false,
  });

  Future<void> _updateStatus(BuildContext context, String newStatus) async {
    final itemId = data['itemId'] as String?;
    final qty = (data['qty'] ?? 1) as int;

    await FirebaseFirestore.instance.collection('loans').doc(loanId).update({
      'status': newStatus,
    });
    if ((newStatus == 'Selesai' ||
            newStatus == 'Dibatalkan' ||
            newStatus == 'Ditolak') &&
        itemId != null &&
        itemId.isNotEmpty) {
      await FirebaseFirestore.instance.collection('items').doc(itemId).update({
        'available': FieldValue.increment(qty),
      });
    }
    if (context.mounted) {
      final msg = newStatus == 'Dibatalkan'
          ? 'Pengajuan pinjaman berhasil dibatalkan'
          : newStatus == 'Ditolak'
          ? 'Pengajuan pinjaman ditolak'
          : newStatus == 'Aktif'
          ? 'Pinjaman disetujui'
          : 'Barang telah dikembalikan';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: (newStatus == 'Dibatalkan' || newStatus == 'Ditolak')
              ? Colors.red
              : AppTheme.primaryGreen,
        ),
      );
      Navigator.pop(context);
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = data['status'] ?? 'Menunggu';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pinjaman'),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${data['qty'] ?? 1} ${data['itemName'] ?? '-'}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Status: $status',
                    style: const TextStyle(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(height: 24),
                  _infoRow('Peminjam', data['borrowerName'] ?? '-'),
                  _infoRow('Tanggal Pinjam', data['borrowDate'] ?? '-'),
                  _infoRow('Jadwal Kembali', data['returnDate'] ?? '-'),
                  _infoRow(
                    'Keperluan',
                    (data['note'] ?? '').toString().isEmpty
                        ? '-'
                        : data['note'],
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (status == 'Menunggu' && isPengelola) ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _updateStatus(context, 'Aktif'),
                child: const Text('Setujui Pinjaman (Pengurus)'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _updateStatus(context, 'Ditolak'),
                child: const Text('Tolak Pinjaman'),
              ),
            ],
            if (status == 'Menunggu' && !isPengelola) ...[
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _updateStatus(context, 'Dibatalkan'),
                child: const Text('Batalkan Pinjaman'),
              ),
            ],
            if (status == 'Aktif' && isPengelola)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _updateStatus(context, 'Selesai'),
                child: const Text('Tandai Sudah Dikembalikan'),
              ),
          ],
        ),
      ),
    );
  }
}
