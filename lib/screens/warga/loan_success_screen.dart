import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../models/loan_model.dart';
import '../../services/hardware_service.dart';
import '../../theme/app_theme.dart';
import 'loan_detail_screen.dart';

class LoanSuccessScreen extends StatelessWidget {
  final LoanModel loan;

  const LoanSuccessScreen({super.key, required this.loan});

  @override
  Widget build(BuildContext context) {
    final shareText = 'Halo Pengurus RT,\n'
        'Saya telah mengajukan peminjaman inventaris RT melalui Pinjam.In RT:\n'
        '- ID Pinjaman: ${loan.id}\n'
        '- Barang: ${loan.jumlah}x ${loan.itemName}\n'
        '- Tanggal: ${DateFormat('dd MMM yyyy').format(loan.tglMulai)} s/d ${DateFormat('dd MMM yyyy').format(loan.tglSelesai)}\n'
        '- Keperluan: ${loan.keperluan}\n'
        'Mohon persetujuannya. Terima kasih!';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Pengajuan Terkirim!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'ID Pinjaman: ${loan.id}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Pengajuan ${loan.jumlah}x ${loan.itemName} sedang menunggu persetujuan Pengurus RT.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => HardwareService.instance
                    .shareLoanDetails(context, text: shareText),
                icon: const Icon(Icons.share_rounded),
                label: const Text('Bagikan Rincian ke WhatsApp'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoanDetailScreen(loanId: loan.id),
                    ),
                  );
                },
                child: const Text('Lihat Detail Peminjaman'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('Kembali ke Beranda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
