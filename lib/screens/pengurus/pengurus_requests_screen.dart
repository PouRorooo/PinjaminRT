import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import '../warga/loan_detail_screen.dart';

class PengurusRequestsScreen extends StatefulWidget {
  const PengurusRequestsScreen({super.key});

  @override
  State<PengurusRequestsScreen> createState() => _PengurusRequestsScreenState();
}

class _PengurusRequestsScreenState extends State<PengurusRequestsScreen> {
  String _filter = 'Menunggu';
  static const _filters = ['Menunggu', 'Aktif', 'Selesai', 'Semua'];

  Future<void> _showRejectDialog(BuildContext context, String loanId) async {
    final controller = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Pengajuan'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Masukkan alasan penolakan',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<AppState>().rejectLoan(loanId, controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loans = state.loans.where((l) {
      if (_filter == 'Menunggu') return l.status == 'Menunggu';
      if (_filter == 'Aktif') return l.isActive;
      if (_filter == 'Selesai') {
        return l.status == 'Dikembalikan' || l.status == 'Ditolak';
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Permintaan Peminjaman')),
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
            child: loans.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada permintaan pada kategori ini.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: loans.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final loan = loans[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${loan.jumlah}x ${loan.itemName}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  StatusBadge(status: loan.status),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Pemohon: ${loan.userName}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              Text(
                                'Jadwal: ${DateFormat('dd MMM').format(loan.tglMulai)} - ${DateFormat('dd MMM yyyy').format(loan.tglSelesai)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                'Keperluan: ${loan.keperluan}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (loan.isDocumentationIncomplete) ...[
                                const SizedBox(height: 6),
                                const Text(
                                  '⚠ Dokumentasi foto belum lengkap',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.warningText,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  if (loan.status == 'Menunggu') ...[
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _showRejectDialog(context, loan.id),
                                        child: const Text('Tolak'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            state.approveLoan(loan.id),
                                        child: const Text('Setujui'),
                                      ),
                                    ),
                                  ] else if (loan.status == 'Disetujui') ...[
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            state.markPickedUp(loan.id),
                                        child: const Text('Tandai Diambil'),
                                      ),
                                    ),
                                  ] else if (loan.status == 'Dipinjam') ...[
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            state.confirmReturn(loan.id),
                                        child: const Text(
                                            'Konfirmasi Pengembalian'),
                                      ),
                                    ),
                                  ] else ...[
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => LoanDetailScreen(
                                                  loanId: loan.id),
                                            ),
                                          );
                                        },
                                        child: const Text('Lihat Detail'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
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
