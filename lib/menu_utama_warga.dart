import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class HomeWargaScreen extends StatelessWidget {
  final String userId;
  final bool isPengelola;
  final String userName;
  final String userAddress;
  final VoidCallback? onSeeAll;
  final VoidCallback? onOpenLoans;
  const HomeWargaScreen({
    super.key,
    this.userId = '',
    this.isPengelola = false,
    this.userName = 'Warga',
    this.userAddress = 'RT - / RW - · -',
    this.onSeeAll,
    this.onOpenLoans,
  });

  String _timeAgo(Object? value) {
    if (value is! Timestamp) return '';
    final diff = DateTime.now().difference(value.toDate());
    if (diff.inMinutes < 1) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  Widget _bellButton(
    BuildContext context,
    List<QueryDocumentSnapshot<Object?>> pendingLoans,
  ) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifikasi',
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => _showPendingLoans(context, pendingLoans),
        ),
        if (pendingLoans.isNotEmpty)
          Positioned(
            right: 5,
            top: 5,
            child: Container(
              constraints: const BoxConstraints(minWidth: 17),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                pendingLoans.length > 99 ? '99+' : '${pendingLoans.length}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showPendingLoans(
    BuildContext context,
    List<QueryDocumentSnapshot<Object?>> pendingLoans,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPengelola ? 'Pengajuan Pinjaman' : 'Pinjaman Saya',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isPengelola
                      ? 'Menunggu persetujuanmu.'
                      : 'Menunggu persetujuan pengelola.',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
                const SizedBox(height: 12),
                if (pendingLoans.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Tidak ada pengajuan yang menunggu.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: pendingLoans.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final data =
                            pendingLoans[index].data() as Map<String, dynamic>;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange.withValues(
                              alpha: 0.15,
                            ),
                            child: const Icon(
                              Icons.inventory_2_outlined,
                              color: Colors.orange,
                            ),
                          ),
                          title: Text(
                            '${data['qty'] ?? 1} ${data['itemName'] ?? '-'}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${data['borrowerName'] ?? '-'} • '
                            '${_timeAgo(data['createdAt'])}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            onOpenLoans?.call();
                          },
                        );
                      },
                    ),
                  ),
                if (pendingLoans.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        onOpenLoans?.call();
                      },
                      child: const Text('Lihat semua pinjaman'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _iconForCategory(String cat) {
    if (cat == 'Kursi') return Icons.chair_rounded;
    if (cat == 'Meja') return Icons.table_restaurant_rounded;
    return Icons.inventory_2_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final loansCollection = FirebaseFirestore.instance.collection('loans');
    final Stream<QuerySnapshot> loansStream = isPengelola
        ? loansCollection.orderBy('createdAt', descending: true).snapshots()
        : loansCollection.where('userId', isEqualTo: userId).snapshots();

    return SafeArea(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('items').snapshots(),
        builder: (context, itemsSnap) {
          final itemDocs = itemsSnap.data?.docs ?? [];
          int totalAvailable = 0;
          for (final d in itemDocs) {
            totalAvailable +=
                ((d.data() as Map<String, dynamic>)['available'] ?? 0) as int;
          }

          return StreamBuilder<QuerySnapshot>(
            stream: loansStream,
            builder: (context, loansSnap) {
              final loanDocs = [...?loansSnap.data?.docs];
              if (!isPengelola) {
                // Warga hanya menerima pinjamannya sendiri; urutkan di klien
                // agar tidak perlu composite index Firestore.
                loanDocs.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  final aTime = aData['createdAt'];
                  final bTime = bData['createdAt'];
                  if (aTime is Timestamp && bTime is Timestamp) {
                    return bTime.compareTo(aTime);
                  }
                  return 0;
                });
              }
              final activeLoans = loanDocs.where((d) {
                final st = (d.data() as Map<String, dynamic>)['status'];
                return st == 'Menunggu' || st == 'Aktif';
              }).toList();
              final pendingLoans = loanDocs.where((d) {
                final st = (d.data() as Map<String, dynamic>)['status'];
                return st == 'Menunggu';
              }).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header sapaan & lonceng
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, $userName 👋',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                userAddress,
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _bellButton(context, pendingLoans),
                      ],
                    ),
                    if (isPengelola && pendingLoans.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onOpenLoans,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.orange.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active_outlined,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${pendingLoans.length} pengajuan menunggu '
                                  'persetujuan',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const Text(
                                'Lihat',
                                style: TextStyle(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Banner hijau ringkasan REALTIME
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Barang bersama,\nmanfaat untuk semua.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                '${activeLoans.length} ',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'Pinjaman aktif',
                                style: TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(width: 24),
                              Text(
                                '$totalAvailable ',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'Unit tersedia',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Pinjaman saya (ambil 1 terbaru yang aktif/menunggu)
                    const Text(
                      'Pinjaman saya',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (activeLoans.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: const Text(
                          'Belum ada pinjaman aktif saat ini.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      )
                    else ...[
                      Builder(
                        builder: (_) {
                          final loan =
                              activeLoans.first.data() as Map<String, dynamic>;
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.inventory_2_rounded,
                                  size: 36,
                                  color: AppTheme.primaryGreen,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${loan['qty'] ?? 1} ${loan['itemName'] ?? '-'}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Kembali: ${loan['returnDate'] ?? '-'}',
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryGreen.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    loan['status'] ?? 'Menunggu',
                                    style: const TextStyle(
                                      color: AppTheme.primaryGreen,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Siap dipinjam (maksimal 4 barang dari Firestore)
                    const Text(
                      'Siap dipinjam',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (itemDocs.isEmpty)
                      const Text(
                        'Belum ada barang di katalog.',
                        style: TextStyle(color: Colors.black54),
                      )
                    else
                      Column(
                        children: [
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: itemDocs.take(4).length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  mainAxisExtent: 150,
                                ),
                            itemBuilder: (context, index) {
                              final item =
                                  itemDocs[index].data()
                                      as Map<String, dynamic>;
                              return _itemCard(
                                item['name'] ?? '-',
                                '${item['available'] ?? 0} dari ${item['total'] ?? 0} tersedia',
                                _iconForCategory(item['category'] ?? ''),
                              );
                            },
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),

                    // Tulisan "Cari Lainnya"
                    Center(
                      child: TextButton(
                        onPressed: onSeeAll,
                        child: const Text(
                          'Cari Lainnya',
                          style: TextStyle(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _itemCard(String name, String stock, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Icon(icon, size: 48, color: AppTheme.primaryGreen)),
          const SizedBox(height: 10),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(
            stock,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
