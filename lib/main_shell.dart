import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'loan_notification_service.dart';
import 'menu_utama_warga.dart';
import 'menu_katalog.dart';
import 'menu_pinjaman.dart';
import 'menu_profil.dart';

class MainShell extends StatefulWidget {
  final String userId;
  final bool isPengelola;
  final String userName;
  final String userAddress;
  const MainShell({
    super.key,
    this.userId = '',
    this.isPengelola = false,
    this.userName = 'Warga',
    this.userAddress = 'RT - / RW - · -',
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  Stream<QuerySnapshot>? _pendingLoansStream;

  @override
  void initState() {
    super.initState();
    if (widget.isPengelola) {
      _pendingLoansStream = FirebaseFirestore.instance
          .collection('loans')
          .where('status', isEqualTo: 'Menunggu')
          .snapshots();
      LoanNotificationService.instance.start();
    }
  }

  @override
  void dispose() {
    LoanNotificationService.instance.stop();
    super.dispose();
  }

  /// Ikon navigasi dengan badge angka notifikasi.
  Widget _navIcon(IconData icon, {int badge = 0}) {
    if (badge <= 0) return Icon(icon);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        Positioned(
          right: -9,
          top: -7,
          child: Container(
            constraints: const BoxConstraints(minWidth: 17),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              badge > 99 ? '99+' : '$badge',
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

  Widget _buildNavBar(int pendingCount) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppTheme.primaryGreen,
      unselectedItemColor: Colors.grey,
      onTap: (index) => setState(() => _selectedIndex = index),
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Beranda',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_outlined),
          label: 'Katalog',
        ),
        BottomNavigationBarItem(
          icon: _navIcon(Icons.receipt_long_outlined, badge: pendingCount),
          label: 'Pinjaman',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeWargaScreen(
        userId: widget.userId,
        isPengelola: widget.isPengelola,
        userName: widget.userName,
        userAddress: widget.userAddress,
        onSeeAll: () => setState(() => _selectedIndex = 1),
        onOpenLoans: () => setState(() => _selectedIndex = 2),
      ),
      KatalogScreen(isPengelola: widget.isPengelola, userName: widget.userName),
      MenuPinjaman(userId: widget.userId, isPengelola: widget.isPengelola),
      ProfileScreen(
        isPengelola: widget.isPengelola,
        userName: widget.userName,
        userAddress: widget.userAddress,
      ),
    ];

    final body = pages[_selectedIndex];

    // Warga tidak perlu badge pengajuan; cukup tampilkan navigasi biasa.
    if (!widget.isPengelola || _pendingLoansStream == null) {
      return Scaffold(body: body, bottomNavigationBar: _buildNavBar(0));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: _pendingLoansStream,
      builder: (context, snapshot) {
        final pendingCount = snapshot.data?.docs.length ?? 0;
        return Scaffold(
          body: body,
          bottomNavigationBar: _buildNavBar(pendingCount),
        );
      },
    );
  }
}
