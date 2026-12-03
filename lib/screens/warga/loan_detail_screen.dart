import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../services/hardware_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class LoanDetailScreen extends StatelessWidget {
  final String loanId;

  const LoanDetailScreen({super.key, required this.loanId});

  Future<void> _pickPhoto(
    BuildContext context, {
    required bool isAwal,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Ambil Foto dengan Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Pilih dari Galeri (Fallback)'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return;
    final path = await HardwareService.instance.pickAndSaveConditionPhoto(
      source: source,
      prefix: isAwal ? 'awal_$loanId' : 'akhir_$loanId',
    );
    if (path != null && context.mounted) {
      await context.read<AppState>().attachLoanPhoto(
            loanId,
            isAwal: isAwal,
            path: path,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAwal
                  ? 'Foto kondisi awal berhasil disimpan.'
                  : 'Foto kondisi akhir berhasil disimpan.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loan = state.getLoanById(loanId);
    final user = state.currentUser;

    if (loan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Peminjaman')),
        body: const Center(child: Text('Data peminjaman tidak ditemukan.')),
      );
    }

    final shareText = 'Rincian Peminjaman Pinjam.In RT\n'
        'ID: ${loan.id}\n'
        'Peminjam: ${loan.userName}\n'
        'Barang: ${loan.jumlah}x ${loan.itemName}\n'
        'Tanggal: ${DateFormat('dd MMM yyyy').format(loan.tglMulai)} - ${DateFormat('dd MMM yyyy').format(loan.tglSelesai)}\n'
        'Status: ${loan.status}';

    return Scaffold(
      appBar: AppBar(
        title: Text(loan.id),
        actions: [
          IconButton(
            tooltip: 'Bagikan ke WhatsApp',
            icon: const Icon(Icons.share_rounded),
            onPressed: () => HardwareService.instance
                .shareLoanDetails(context, text: shareText),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${loan.jumlah}x ${loan.itemName}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      StatusBadge(status: loan.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _infoRow('Peminjam', loan.userName),
                  const SizedBox(height: 6),
                  _infoRow(
                    'Tanggal Pinjam',
                    DateFormat('dd MMM yyyy').format(loan.tglMulai),
                  ),
                  const SizedBox(height: 6),
                  _infoRow(
                    'Tanggal Kembali',
                    DateFormat('dd MMM yyyy').format(loan.tglSelesai),
                  ),
                  const SizedBox(height: 6),
                  _infoRow('Keperluan', loan.keperluan),
                  if (loan.catatan.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _infoRow('Catatan', loan.catatan),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (loan.isDocumentationIncomplete)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.warningText),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Dokumentasi foto kondisi belum lengkap.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warningText,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const Text(
            'Dokumentasi Kondisi Barang (Kamera)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _PhotoBox(
                  title: 'Foto Kondisi Awal',
                  path: loan.fotoAwal,
                  onTap: () => _pickPhoto(context, isAwal: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PhotoBox(
                  title: 'Foto Kondisi Akhir',
                  path: loan.fotoAkhir,
                  onTap: () => _pickPhoto(context, isAwal: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Aksi Warga saat disetujui -> tandai barang diambil
          if (user != null && !user.isPengurus && loan.status == 'Disetujui')
            ElevatedButton.icon(
              onPressed: () async {
                await state.markPickedUp(loan.id);
              },
              icon: const Icon(Icons.inventory_rounded),
              label: const Text('Konfirmasi Barang Sudah Diambil'),
            ),

          // Aksi Pengurus langsung dari detail jika dibutuhkan
          if (user != null && user.isPengurus && loan.status == 'Dipinjam')
            ElevatedButton.icon(
              onPressed: () async {
                await state.confirmReturn(loan.id);
              },
              icon: const Icon(Icons.assignment_turned_in_rounded),
              label: const Text('Konfirmasi Barang Dikembalikan'),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 115,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _PhotoBox extends StatelessWidget {
  final String title;
  final String? path;
  final VoidCallback onTap;

  const _PhotoBox({
    required this.title,
    required this.path,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = path != null && path!.isNotEmpty && File(path!).existsSync();

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              SizedBox(
                height: 110,
                width: double.infinity,
                child: hasFile
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(path!),
                          fit: BoxFit.cover,
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt_outlined,
                                color: AppColors.primary, size: 28),
                            SizedBox(height: 6),
                            Text(
                              'Ambil Foto',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
