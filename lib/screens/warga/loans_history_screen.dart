import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'loan_detail_screen.dart';

class LoansHistoryScreen extends StatefulWidget {
  const LoansHistoryScreen({super.key});

  @override
  State<LoansHistoryScreen> createState() => _LoansHistoryScreenState();
}

class _LoansHistoryScreenState extends State<LoansHistoryScreen> {
  String _filter = 'Semua';
  static const _filters = ['Semua', 'Aktif', 'Menunggu', 'Riwayat'];

  @override
  Widget build(BuildContext context) {
    final loans = context.watch<AppState>().currentUserLoans;

    final filtered = loans.where((l) {
      if (_filter == 'Aktif') return l.isActive;
      if (_filter == 'Menunggu') return l.status == 'Menunggu';
      if (_filter == 'Riwayat') {
        return l.status == 'Dikembalikan' || l.status == 'Ditolak';
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman Saya')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final selected = _filter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada data peminjaman.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final loan = filtered[index];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    LoanDetailScreen(loanId: loan.id),
                              ),
                            );
                          },
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${loan.jumlah}x ${loan.itemName}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              StatusBadge(status: loan.status),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${loan.id} • ${DateFormat('dd MMM').format(loan.tglMulai)} - ${DateFormat('dd MMM yyyy').format(loan.tglSelesai)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  loan.keperluan,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
