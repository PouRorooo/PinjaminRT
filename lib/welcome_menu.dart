import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'login_menu.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Logo & Nama Aplikasi
              const Row(
                children: [
                  Icon(Icons.home_work_rounded, color: AppTheme.primaryGreen),
                  SizedBox(width: 8),
                  Text(
                    'PinjamRT',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Spacer(),

              // 2. Placeholder Ilustrasi (nanti bisa diganti gambar asset)
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  size: 96,
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'DARI WARGA, UNTUK WARGA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.2,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),

              // 3. Judul & Subjudul
              const Text(
                'Kebutuhan bersama,\njadi lebih mudah.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pinjam kursi, meja, dan perlengkapan RT untuk momen kebersamaan di lingkungan kita.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const Spacer(),

              // 4. Tombol Aksi
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ); // ke halaman Login
                },
                child: const Text('Mulai meminjam →'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: const Text(
                  'Sudah punya akun? Masuk',
                  style: TextStyle(color: AppTheme.textDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
