import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class ItemArtWidget extends StatelessWidget {
  final String art;
  final double size;

  const ItemArtWidget({
    super.key,
    required this.art,
    this.size = 44,
  });

  IconData _resolveIcon() {
    switch (art) {
      case 'chair':
        return Icons.chair_alt_rounded;
      case 'table':
        return Icons.table_restaurant_rounded;
      case 'tent':
        return Icons.holiday_village_rounded;
      case 'speaker':
        return Icons.speaker_rounded;
      case 'projector':
        return Icons.videocam_rounded;
      case 'mat':
        return Icons.layers_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(
          _resolveIcon(),
          size: size,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
