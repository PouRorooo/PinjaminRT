import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status) {
      case 'Tersedia':
      case 'Disetujui':
        bg = AppColors.primarySoft;
        fg = AppColors.primary;
        break;
      case 'Menunggu':
      case 'Dipinjam':
        bg = AppColors.warningBg;
        fg = AppColors.warningText;
        break;
      case 'Dalam Perbaikan':
      case 'Ditolak':
        bg = AppColors.dangerBg;
        fg = AppColors.dangerText;
        break;
      case 'Dikembalikan':
        bg = AppColors.infoBg;
        fg = AppColors.infoText;
        break;
      default:
        bg = AppColors.primarySoft;
        fg = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
