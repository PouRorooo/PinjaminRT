import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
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

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeWargaScreen(
        userId: widget.userId,
        isPengelola: widget.isPengelola,
        userName: widget.userName,
        userAddress: widget.userAddress,
        onSeeAll: () => setState(() => _selectedIndex = 1),
      ),
      KatalogScreen(isPengelola: widget.isPengelola, userName: widget.userName),
      MenuPinjaman(userId: widget.userId, isPengelola: widget.isPengelola),
      ProfileScreen(
        isPengelola: widget.isPengelola,
        userName: widget.userName,
        userAddress: widget.userAddress,
      ),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryGreen,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            label: 'Katalog',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Pinjaman',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
