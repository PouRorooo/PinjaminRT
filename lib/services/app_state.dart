import 'package:flutter/foundation.dart';
import '../models/item_model.dart';
import '../models/loan_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'hardware_service.dart';
import 'local_storage_service.dart';

class AppState extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  List<UserModel> _users = [];
  List<ItemModel> _items = [];
  List<LoanModel> _loans = [];
  List<NotificationModel> _notifications = [];
  String? _currentUserId;

  List<UserModel> get users => List.unmodifiable(_users);
  List<ItemModel> get items => List.unmodifiable(_items);
  List<LoanModel> get loans => List.unmodifiable(_loans);

  UserModel? get currentUser {
    if (_currentUserId == null) return null;
    try {
      return _users.firstWhere((u) => u.id == _currentUserId);
    } catch (_) {
      return null;
    }
  }

  bool get isLoggedIn => currentUser != null;

  List<NotificationModel> get currentUserNotifications {
    final user = currentUser;
    if (user == null) return [];
    final list = _notifications.where((n) => n.userId == user.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int get unreadNotificationCount =>
      currentUserNotifications.where((n) => !n.read).length;

  List<LoanModel> get currentUserLoans {
    final user = currentUser;
    if (user == null) return [];
    final list = _loans.where((l) => l.userId == user.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> initialize() async {
    if (_isInitialized) return;
    _users = await _storage.loadUsers();
    _items = await _storage.loadItems();
    _loans = await _storage.loadLoans();
    _notifications = await _storage.loadNotifications();
    _currentUserId = await _storage.getCurrentUserId();

    if (_users.isEmpty || _items.isEmpty) {
      await _seedInitialData();
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _seedInitialData() async {
    final now = DateTime.now();
    _users = [
      UserModel(
        id: 'u_warga_1',
        nama: 'Audivo Seftutiano',
        nomorWhatsApp: '081234567890',
        alamat: 'Jl. Melati No. 12',
        rt: 'RT 004 / RW 002',
        role: 'warga',
        password: '123456',
        verified: true,
        joinedAt: now.subtract(const Duration(days: 60)),
        totalLoans: 2,
      ),
      UserModel(
        id: 'u_pengurus_1',
        nama: 'Bpk. Budi Santoso',
        nomorWhatsApp: '081298765432',
        alamat: 'Jl. Melati No. 01 (Ketua RT)',
        rt: 'RT 004 / RW 002',
        role: 'pengurus',
        password: '123456',
        verified: true,
        joinedAt: now.subtract(const Duration(days: 180)),
        totalLoans: 0,
      ),
    ];

    _items = [
      const ItemModel(
        id: 'itm_1',
        nama: 'Kursi plastik',
        kategori: 'Kursi',
        total: 50,
        reserved: 20,
        kondisi: 'Baik',
        lokasi: 'Gudang Balai RT 04',
        maxPerLoan: 25,
        deskripsi:
            'Kursi plastik kokoh warna hijau untuk acara hajatan, rapat warga, atau pengajian.',
        art: 'chair',
      ),
      const ItemModel(
        id: 'itm_2',
        nama: 'Meja lipat',
        kategori: 'Meja',
        total: 10,
        reserved: 2,
        kondisi: 'Baik',
        lokasi: 'Gudang Balai RT 04',
        maxPerLoan: 5,
        deskripsi:
            'Meja lipat ukuran 120x60 cm dengan rangka besi ringan, mudah dibawa.',
        art: 'table',
      ),
      const ItemModel(
        id: 'itm_3',
        nama: 'Tenda kegiatan',
        kategori: 'Perlengkapan',
        total: 3,
        reserved: 1,
        kondisi: 'Baik',
        lokasi: 'Gudang Samping Poskamling',
        maxPerLoan: 2,
        deskripsi:
            'Tenda lipat ukuran 4x6 meter tahan air lengkap dengan rangka besi.',
        art: 'tent',
      ),
      const ItemModel(
        id: 'itm_4',
        nama: 'Pengeras suara',
        kategori: 'Perlengkapan',
        total: 10,
        reserved: 2,
        kondisi: 'Baik',
        lokasi: 'Sekretariat RT 04',
        maxPerLoan: 2,
        deskripsi:
            'Speaker portable Bluetooth lengkap dengan 2 mikrofon wireless.',
        art: 'speaker',
      ),
      const ItemModel(
        id: 'itm_5',
        nama: 'Proyektor',
        kategori: 'Perlengkapan',
        total: 1,
        reserved: 0,
        kondisi: 'Dalam Perbaikan',
        lokasi: 'Sekretariat RT 04',
        maxPerLoan: 1,
        deskripsi:
            'Proyektor HDMI untuk nobar atau presentasi warga. Saat ini sedang diservis.',
        art: 'projector',
      ),
      const ItemModel(
        id: 'itm_6',
        nama: 'Tikar Lipat',
        kategori: 'Perlengkapan',
        total: 8,
        reserved: 2,
        kondisi: 'Baik',
        lokasi: 'Gudang Balai RT 04',
        maxPerLoan: 4,
        deskripsi:
            'Tikar anyaman plastik ukuran 2x3 meter untuk acara lesehan warga.',
        art: 'mat',
      ),
    ];

    final tomorrow = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));

    _loans = [
      LoanModel(
        id: 'PINJ-2026-001',
        userId: 'u_warga_1',
        userName: 'Audivo Seftutiano',
        itemId: 'itm_1',
        itemName: 'Kursi plastik',
        jumlah: 20,
        tglMulai: yesterday,
        tglSelesai: tomorrow,
        status: 'Dipinjam',
        keperluan: 'Arisan & Pengajian Bulanan Blok C',
        catatan: 'Diambil sore hari setelah Ashar',
        createdAt: yesterday.subtract(const Duration(days: 1)),
        updatedAt: yesterday,
      ),
      LoanModel(
        id: 'PINJ-2026-002',
        userId: 'u_warga_1',
        userName: 'Audivo Seftutiano',
        itemId: 'itm_2',
        itemName: 'Meja lipat',
        jumlah: 2,
        tglMulai: now.subtract(const Duration(days: 14)),
        tglSelesai: now.subtract(const Duration(days: 12)),
        status: 'Dikembalikan',
        keperluan: 'Kerja Bakti Posyandu',
        catatan: 'Sudah dikembalikan bersih',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 12)),
      ),
    ];

    _notifications = [
      NotificationModel(
        id: 'notif_1',
        userId: 'u_warga_1',
        title: 'Pengingat H-1 Pengembalian',
        body:
            'Pinjaman 20x Kursi plastik (PINJ-2026-001) berakhir besok. Jangan lupa siapkan foto kondisi akhir saat mengembalikan.',
        type: 'reminder_h1',
        loanId: 'PINJ-2026-001',
        read: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'notif_2',
        userId: 'u_warga_1',
        title: 'Peminjaman Disetujui',
        body:
            'Pengajuan Kursi plastik Anda telah disetujui Pengurus RT. Silakan dokumentasikan kondisi awal saat pengambilan.',
        type: 'approval',
        loanId: 'PINJ-2026-001',
        read: true,
        createdAt: yesterday.subtract(const Duration(days: 1)),
      ),
    ];

    await _persistAll();
  }

  Future<void> _persistAll() async {
    await _storage.saveUsers(_users);
    await _storage.saveItems(_items);
    await _storage.saveLoans(_loans);
    await _storage.saveNotifications(_notifications);
    await _storage.setCurrentUserId(_currentUserId);
  }

  // --- AUTHENTICATION & PROFILE ---

  Future<String?> login(String whatsapp, String password) async {
    final cleaned = whatsapp.trim();
    try {
      final user = _users.firstWhere(
        (u) => u.nomorWhatsApp == cleaned && u.password == password,
      );
      _currentUserId = user.id;
      await _storage.setCurrentUserId(_currentUserId);
      notifyListeners();
      return null;
    } catch (_) {
      return 'Nomor WhatsApp atau kata sandi salah.';
    }
  }

  Future<void> loginAsDemoRole(String role) async {
    final target = _users.firstWhere(
      (u) => u.role == role,
      orElse: () => _users.first,
    );
    _currentUserId = target.id;
    await _storage.setCurrentUserId(_currentUserId);
    notifyListeners();
  }

  Future<String?> registerWarga({
    required String nama,
    required String nomorWhatsApp,
    required String alamat,
    required String rt,
    required String password,
  }) async {
    final cleanedWa = nomorWhatsApp.trim();
    if (_users.any((u) => u.nomorWhatsApp == cleanedWa)) {
      return 'Nomor WhatsApp sudah terdaftar.';
    }
    final newUser = UserModel(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      nama: nama.trim(),
      nomorWhatsApp: cleanedWa,
      alamat: alamat.trim(),
      rt: rt.trim(),
      role: 'warga',
      password: password,
      verified: true,
      joinedAt: DateTime.now(),
      totalLoans: 0,
    );
    _users.add(newUser);
    _currentUserId = newUser.id;
    await _persistAll();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUserId = null;
    await _storage.setCurrentUserId(null);
    notifyListeners();
  }

  /// Memudahkan demo beralih peran antara Warga dan Pengurus RT dari halaman Profil.
  Future<void> switchRoleDemo() async {
    final current = currentUser;
    if (current == null) return;
    final targetRole = current.isPengurus ? 'warga' : 'pengurus';
    await loginAsDemoRole(targetRole);
  }

  Future<void> updateProfile({
    required String nama,
    required String nomorWhatsApp,
    required String alamat,
    required String rt,
  }) async {
    final idx = _users.indexWhere((u) => u.id == _currentUserId);
    if (idx == -1) return;
    _users[idx] = _users[idx].copyWith(
      nama: nama.trim(),
      nomorWhatsApp: nomorWhatsApp.trim(),
      alamat: alamat.trim(),
      rt: rt.trim(),
    );
    await _storage.saveUsers(_users);
    notifyListeners();
  }

  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final idx = _users.indexWhere((u) => u.id == _currentUserId);
    if (idx == -1) return 'Pengguna tidak ditemukan.';
    if (_users[idx].password != oldPassword) {
      return 'Kata sandi lama tidak sesuai.';
    }
    _users[idx] = _users[idx].copyWith(password: newPassword);
    await _storage.saveUsers(_users);
    notifyListeners();
    return null;
  }

  // --- BOOKING CONFLICT & LOAN FLOW ---

  ItemModel? getItemById(String itemId) {
    try {
      return _items.firstWhere((i) => i.id == itemId);
    } catch (_) {
      return null;
    }
  }

  LoanModel? getLoanById(String loanId) {
    try {
      return _loans.firstWhere((l) => l.id == loanId);
    } catch (_) {
      return null;
    }
  }

  /// Menghitung sisa stok yang tersedia pada rentang tanggal [start]..[end]
  /// untuk mencegah jadwal bentrok antarwarga.
  int availableStockForRange(String itemId, DateTime start, DateTime end) {
    final item = getItemById(itemId);
    if (item == null || item.kondisi == 'Dalam Perbaikan') return 0;

    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);

    int maxBookedOnAnyDay = 0;
    for (DateTime day = s;
        !day.isAfter(e);
        day = day.add(const Duration(days: 1))) {
      int booked = 0;
      for (final loan in _loans) {
        if (loan.itemId != itemId) continue;
        if (loan.status != 'Menunggu' &&
            loan.status != 'Disetujui' &&
            loan.status != 'Dipinjam') {
          continue;
        }
        final ls = DateTime(
            loan.tglMulai.year, loan.tglMulai.month, loan.tglMulai.day);
        final le = DateTime(
            loan.tglSelesai.year, loan.tglSelesai.month, loan.tglSelesai.day);
        if (!day.isBefore(ls) && !day.isAfter(le)) {
          booked += loan.jumlah;
        }
      }
      if (booked > maxBookedOnAnyDay) {
        maxBookedOnAnyDay = booked;
      }
    }

    return (item.total - maxBookedOnAnyDay).clamp(0, item.total);
  }

  Future<LoanModel?> submitLoan({
    required ItemModel item,
    required int jumlah,
    required DateTime tglMulai,
    required DateTime tglSelesai,
    required String keperluan,
    required String catatan,
  }) async {
    final user = currentUser;
    if (user == null) return null;

    final now = DateTime.now();
    final shortCode = (100 + (_loans.length + 1)).toString().padLeft(3, '0');
    final loan = LoanModel(
      id: 'PINJ-${now.year}-$shortCode',
      userId: user.id,
      userName: user.nama,
      itemId: item.id,
      itemName: item.nama,
      jumlah: jumlah,
      tglMulai: tglMulai,
      tglSelesai: tglSelesai,
      status: 'Menunggu',
      keperluan: keperluan.trim(),
      catatan: catatan.trim(),
      createdAt: now,
      updatedAt: now,
    );

    _loans.insert(0, loan);

    // Tambah totalLoans user
    final uIdx = _users.indexWhere((u) => u.id == user.id);
    if (uIdx != -1) {
      _users[uIdx] = _users[uIdx].copyWith(
        totalLoans: _users[uIdx].totalLoans + 1,
      );
    }

    // Kirim notifikasi ke semua Pengurus RT
    for (final pengurus in _users.where((u) => u.isPengurus)) {
      _notifications.insert(
        0,
        NotificationModel(
          id: 'notif_${now.millisecondsSinceEpoch}_${pengurus.id}',
          userId: pengurus.id,
          title: 'Pengajuan Baru: ${item.nama}',
          body:
              '${user.nama} mengajukan $jumlah x ${item.nama} untuk "$keperluan".',
          type: 'request',
          loanId: loan.id,
          read: false,
          createdAt: now,
        ),
      );
    }

    await HardwareService.instance.triggerHapticSuccess();
    await _persistAll();
    notifyListeners();
    return loan;
  }

  Future<void> approveLoan(String loanId) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final loan = _loans[idx];
    _loans[idx] = loan.copyWith(status: 'Disetujui');

    // Reserve stok barang
    final itemIdx = _items.indexWhere((i) => i.id == loan.itemId);
    if (itemIdx != -1) {
      final item = _items[itemIdx];
      _items[itemIdx] = item.copyWith(
        reserved: (item.reserved + loan.jumlah).clamp(0, item.total),
      );
    }

    _notifications.insert(
      0,
      NotificationModel(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        userId: loan.userId,
        title: 'Peminjaman Disetujui (${loan.id})',
        body:
            'Pengajuan ${loan.jumlah}x ${loan.itemName} telah disetujui. Ambil barang & ambil foto kondisi awal.',
        type: 'approval',
        loanId: loan.id,
        read: false,
        createdAt: DateTime.now(),
      ),
    );

    await HardwareService.instance.triggerHapticSuccess();
    await _persistAll();
    notifyListeners();
  }

  Future<void> rejectLoan(String loanId, String reason) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final loan = _loans[idx];
    _loans[idx] = loan.copyWith(
      status: 'Ditolak',
      catatan: reason.trim().isEmpty ? loan.catatan : reason.trim(),
    );

    _notifications.insert(
      0,
      NotificationModel(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        userId: loan.userId,
        title: 'Peminjaman Ditolak (${loan.id})',
        body: reason.trim().isEmpty
            ? 'Pengajuan ${loan.itemName} belum dapat disetujui.'
            : 'Alasan: ${reason.trim()}',
        type: 'rejection',
        loanId: loan.id,
        read: false,
        createdAt: DateTime.now(),
      ),
    );

    await _persistAll();
    notifyListeners();
  }

  Future<void> markPickedUp(String loanId, {String? fotoAwal}) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    _loans[idx] = _loans[idx].copyWith(
      status: 'Dipinjam',
      fotoAwal: fotoAwal ?? _loans[idx].fotoAwal,
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> confirmReturn(String loanId, {String? fotoAkhir}) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    final loan = _loans[idx];
    _loans[idx] = loan.copyWith(
      status: 'Dikembalikan',
      fotoAkhir: fotoAkhir ?? loan.fotoAkhir,
    );

    // Kembalikan stok reserved
    final itemIdx = _items.indexWhere((i) => i.id == loan.itemId);
    if (itemIdx != -1) {
      final item = _items[itemIdx];
      _items[itemIdx] = item.copyWith(
        reserved: (item.reserved - loan.jumlah).clamp(0, item.total),
      );
    }

    _notifications.insert(
      0,
      NotificationModel(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        userId: loan.userId,
        title: 'Pengembalian Dikonfirmasi',
        body:
            'Terima kasih! Pengembalian ${loan.jumlah}x ${loan.itemName} (${loan.id}) telah dicatat.',
        type: 'return',
        loanId: loan.id,
        read: false,
        createdAt: DateTime.now(),
      ),
    );

    await HardwareService.instance.triggerHapticSuccess();
    await _persistAll();
    notifyListeners();
  }

  Future<void> attachLoanPhoto(
    String loanId, {
    required bool isAwal,
    required String path,
  }) async {
    final idx = _loans.indexWhere((l) => l.id == loanId);
    if (idx == -1) return;
    _loans[idx] = isAwal
        ? _loans[idx].copyWith(fotoAwal: path)
        : _loans[idx].copyWith(fotoAkhir: path);
    await _persistAll();
    notifyListeners();
  }

  // --- INVENTORY MANAGEMENT (PENGURUS) ---

  Future<void> addItem({
    required String nama,
    required String kategori,
    required int total,
    required String kondisi,
    required String lokasi,
    required int maxPerLoan,
    required String deskripsi,
    required String art,
  }) async {
    final item = ItemModel(
      id: 'itm_${DateTime.now().millisecondsSinceEpoch}',
      nama: nama.trim(),
      kategori: kategori,
      total: total,
      reserved: 0,
      kondisi: kondisi,
      lokasi: lokasi.trim(),
      maxPerLoan: maxPerLoan,
      deskripsi: deskripsi.trim(),
      art: art,
    );
    _items.add(item);
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> updateItem(ItemModel updated) async {
    final idx = _items.indexWhere((i) => i.id == updated.id);
    if (idx == -1) return;
    _items[idx] = updated;
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> deleteItem(String itemId) async {
    _items.removeWhere((i) => i.id == itemId);
    await _storage.saveItems(_items);
    notifyListeners();
  }

  // --- NOTIFICATIONS ---

  Future<void> markNotificationRead(String notifId) async {
    final idx = _notifications.indexWhere((n) => n.id == notifId);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(read: true);
    await _storage.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    final user = currentUser;
    if (user == null) return;
    _notifications = _notifications.map((n) {
      if (n.userId == user.id) return n.copyWith(read: true);
      return n;
    }).toList();
    await _storage.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> triggerH1ReminderDemo() async {
    final user = currentUser;
    if (user == null) return;

    final active = _loans.where((l) => l.isActive).toList();
    final targetLoan = active.isNotEmpty ? active.first : (_loans.isNotEmpty ? _loans.first : null);
    final loanId = targetLoan?.id ?? 'PINJ-2026-001';
    final itemLabel = targetLoan != null
        ? '${targetLoan.jumlah}x ${targetLoan.itemName}'
        : 'Inventaris RT';

    const title = 'Pengingat H-1 Pengembalian Barang RT';
    final body =
        'Batas peminjaman $itemLabel ($loanId) besok. Mohon siapkan pengembalian & foto kondisi akhir.';

    _notifications.insert(
      0,
      NotificationModel(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        userId: user.id,
        title: title,
        body: body,
        type: 'reminder_h1',
        loanId: loanId,
        read: false,
        createdAt: DateTime.now(),
      ),
    );

    await _storage.saveNotifications(_notifications);
    await HardwareService.instance.showLocalNotification(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      title: title,
      body: body,
    );
    notifyListeners();
  }
}
