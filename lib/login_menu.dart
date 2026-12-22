import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'auth_session.dart';
import 'phone_utils.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _rememberMe = false;
  bool _isPengelola = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadSavedPhone();
  }

  Future<void> _loadSavedPhone() async {
    final savedPhone = await AuthSession.loadPhone();
    if (savedPhone == null || !mounted) return;

    setState(() {
      _phoneController.text = savedPhone;
      _rememberMe = true;
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Nomor WA atau kata sandi salah.';
      case 'invalid-email':
        return 'Format nomor WA tidak valid.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'operation-not-allowed':
        return 'Login Email/Password belum diaktifkan di Firebase Console.';
      default:
        return 'Gagal masuk: ${e.message ?? e.code}';
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _login() async {
    final phone = normalizePhone(_phoneController.text);
    final pass = _passwordController.text;
    final role = _isPengelola ? 'pengelola' : 'warga';

    if (phone.isEmpty || pass.isEmpty) {
      _showError('Nomor WA dan kata sandi wajib diisi!');
      return;
    }
    if (phone.length < 10) {
      _showError('Nomor WA tidak valid.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Di web, "Ingat saya" menentukan sesi disimpan atau tidak.
      // Di Android/iOS, Firebase Auth menyimpan sesi secara lokal.
      if (kIsWeb) {
        try {
          await FirebaseAuth.instance.setPersistence(
            _rememberMe ? Persistence.LOCAL : Persistence.SESSION,
          );
        } catch (_) {
          // Persistence bersifat opsional; jangan gagalkan login.
        }
      }

      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: phoneToAuthEmail(phone),
        password: pass,
      );

      final uid = credential.user!.uid;
      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final data = profile.data();

      if (!profile.exists || data == null) {
        await FirebaseAuth.instance.signOut();
        _showError('Profil akun belum diatur. Hubungi pengelola RT.');
        return;
      }

      final actualRole = (data['role'] ?? 'warga').toString();
      if (actualRole != role) {
        await FirebaseAuth.instance.signOut();
        _showError(
          actualRole == 'pengelola'
              ? 'Akun ini terdaftar sebagai Pengelola RT.'
              : 'Akun ini terdaftar sebagai Warga.',
        );
        return;
      }

      if (_rememberMe) {
        await AuthSession.savePhone(phone);
      } else {
        await AuthSession.clear();
      }

      // AuthGate akan menampilkan MainShell; tutup halaman login.
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      _showError(_authMessage(e));
    } catch (e) {
      _showError('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header: tombol back & logo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 28,
                        height: 28,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'PinjamRT',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Judul
              const Text(
                'Senang bertemu lagi!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Masuk dengan akun warga untuk mulai meminjam inventaris RT.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Warga')),
                      selected: !_isPengelola,
                      selectedColor: AppTheme.primaryGreen,
                      labelStyle: TextStyle(
                        color: !_isPengelola ? Colors.white : AppTheme.textDark,
                      ),
                      onSelected: (_) => setState(() => _isPengelola = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Pengelola RT')),
                      selected: _isPengelola,
                      selectedColor: AppTheme.primaryGreen,
                      labelStyle: TextStyle(
                        color: _isPengelola ? Colors.white : AppTheme.textDark,
                      ),
                      onSelected: (_) => setState(() => _isPengelola = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Input WhatsApp
              const Text(
                'Nomor WhatsApp',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.phone_outlined),
                  hintText: '08xxxxxxxxxx',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Input Kata Sandi
              const Text(
                'Kata sandi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: _hidePassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hidePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Ingat saya & Lupa sandi
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        activeColor: AppTheme.primaryGreen,
                        onChanged: (val) =>
                            setState(() => _rememberMe = val ?? false),
                      ),
                      const Text('Ingat saya'),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Hubungi Pengelola RT untuk reset kata sandi.',
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Lupa kata sandi?',
                      style: TextStyle(color: AppTheme.primaryGreen),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tombol Masuk
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isSubmitting ? null : _login,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Masuk →'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Akun dibuat oleh Pengelola RT. Hubungi pengelola jika belum '
                'punya akun.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
