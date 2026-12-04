import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Menampilkan notifikasi HP saat ada pengajuan pinjaman baru.
///
/// Hanya aktif di Android. Di web, notifikasi cukup berupa badge dan daftar
/// di dalam aplikasi (lihat `HomeWargaScreen` dan `MainShell`).
class LoanNotificationService {
  LoanNotificationService._();

  static final LoanNotificationService instance = LoanNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  StreamSubscription<QuerySnapshot>? _subscription;
  final Set<String> _knownLoanIds = <String>{};
  bool _initialized = false;
  bool _hasLoadedOnce = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _ensureInitialized() async {
    if (_initialized || !_isAndroid) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidSettings),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  /// Mulai mendengarkan pinjaman berstatus "Menunggu".
  Future<void> start() async {
    if (!_isAndroid) return;

    try {
      await _ensureInitialized();
      await _subscription?.cancel();
      _knownLoanIds.clear();
      _hasLoadedOnce = false;

      _subscription = FirebaseFirestore.instance
          .collection('loans')
          .where('status', isEqualTo: 'Menunggu')
          .snapshots()
          .listen(
            (snapshot) {
              final docs = snapshot.docs;

              // Snapshot pertama hanya mencatat pinjaman yang sudah ada,
              // supaya data lama tidak memunculkan notifikasi.
              if (!_hasLoadedOnce) {
                _knownLoanIds.addAll(docs.map((doc) => doc.id));
                _hasLoadedOnce = true;
                return;
              }

              for (final doc in docs) {
                if (_knownLoanIds.contains(doc.id)) continue;
                _knownLoanIds.add(doc.id);
                _showNotification(doc.id, doc.data());
              }

              // Buang ID yang sudah tidak menunggu lagi.
              final currentIds = docs.map((doc) => doc.id).toSet();
              _knownLoanIds.retainWhere(currentIds.contains);
            },
            onError: (Object error) {
              debugPrint('Gagal mendengarkan pinjaman baru: $error');
            },
          );
    } catch (error) {
      // Notifikasi bersifat tambahan; jangan sampai mengganggu aplikasi.
      debugPrint('Notifikasi lokal tidak aktif: $error');
    }
  }

  Future<void> _showNotification(
    String loanId,
    Map<String, dynamic> data,
  ) async {
    final itemName = (data['itemName'] ?? 'Barang').toString();
    final borrower = (data['borrowerName'] ?? 'Warga').toString();
    final qty = data['qty'] ?? 1;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'pengajuan_pinjaman',
        'Pengajuan Pinjaman',
        channelDescription: 'Notifikasi saat ada pengajuan pinjaman baru',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.show(
      id: loanId.hashCode & 0x7fffffff,
      title: 'Pengajuan pinjaman baru',
      body: '$borrower mengajukan $qty $itemName',
      notificationDetails: details,
      payload: loanId,
    );
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
