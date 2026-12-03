import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import '../profile/notifications_screen.dart';
import '../warga/loan_detail_screen.dart';

class PengurusDashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const PengurusDashboardScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    if (user == null) return const SizedBox.shrink();

    final pendingCount =
        state.loans.where((l) => l.status == 'Menunggu').length;
    final activeCount = state.loans.where((l) => l.isActive).length;
    final brokenCount =
        state.items.where((i) => i.kondisi == 'Dalam Perbaikan').length;
    final unread = state.unreadNotificationCount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dasbor Pengurus RT',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text(
              '${user.nama} • ${user.rt}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotificationsScreen()),
                  );
                },
              ),
              if (unread > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.dangerText,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _statCard(
                'Menunggu',
                '$pendingCount',
                Icons.hourglass_top_rounded,
                AppColors.warningText,
                () => onNavigateTab(1),
              ),
              _statCard(
                'Sedang Dipinjam',
                '$activeCount',
                Icons.local_shipping_outlined,
                AppColors.primary,
                () => onNavigateTab(1),
              ),
              _statCard(
                'Total Jenis Aset',
                '${state.items.length}',
                Icons.inventory_2_outlined,
                AppColors.infoText,
                () => onNavigateTab(2),
              ),
              _statCard(
                'Perlu Perbaikan',
                '$brokenCount',
                Icons.build_outlined,
                AppColors.dangerText,
                () => onNavigateTab(2),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Permintaan Terbaru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('Kelola semua'),
              ),
            ],
          ),
          ...state.loans.take(4).map(
                (loan) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LoanDetailScreen(loanId: loan.id),
                        ),
                      );
                    },
                    title: Text(
                      '${loan.userName} • ${loan.jumlah}x ${loan.itemName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      loan.keperluan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: StatusBadge(status: loan.status),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _statCard(
    String label,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
