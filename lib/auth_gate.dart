import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'main_shell.dart';
import 'welcome_menu.dart';

/// Menentukan halaman awal berdasarkan status login Firebase Auth.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        final user = snapshot.data;
        if (user == null) return const WelcomeScreen();

        return _ProfileLoader(user: user);
      },
    );
  }
}

class _ProfileLoader extends StatelessWidget {
  final User user;

  const _ProfileLoader({required this.user});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        if (snapshot.hasError) {
          return _ProfileProblemScreen(
            title: 'Gagal memuat profil',
            message:
                'Pastikan Firestore Rules sudah dipasang dan koleksi users '
                'bisa dibaca oleh akun ini.\n\n${snapshot.error}',
          );
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return _ProfileProblemScreen(
            title: 'Profil belum diatur',
            message:
                'Akun login sudah ada, tetapi dokumen users/${user.uid} '
                'belum dibuat. Buat dokumen tersebut di Firestore dengan '
                'nama, phone, role, rt, rw, dan desa.',
          );
        }

        final data = snapshot.data!.data()!;
        final rt = (data['rt'] ?? '').toString();
        final rw = (data['rw'] ?? '').toString();
        final desa = (data['desa'] ?? '').toString();
        final address = (rt.isNotEmpty || rw.isNotEmpty || desa.isNotEmpty)
            ? 'RT ${rt.isEmpty ? '-' : rt} / RW ${rw.isEmpty ? '-' : rw} · '
                  '${desa.isEmpty ? '-' : desa}'
            : (data['address'] ?? 'RT - / RW - · -').toString();

        return MainShell(
          userId: user.uid,
          isPengelola: data['role'] == 'pengelola',
          userName: (data['name'] ?? 'Warga').toString(),
          userAddress: address,
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _ProfileProblemScreen extends StatelessWidget {
  final String title;
  final String message;

  const _ProfileProblemScreen({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.person_off_outlined,
                size: 56,
                color: AppTheme.primaryGreen,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => FirebaseAuth.instance.signOut(),
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: const Text(
                  'Keluar',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
