import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'auth_gate.dart';

// Nilai Firebase dibaca dari file config saat build/run:
// flutter run --dart-define-from-file=config/firebase.dev.json
// File config asli tidak di-commit ke GitHub.
const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
const String _appId = String.fromEnvironment('FIREBASE_APP_ID');
const String _senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
const String _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const String _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
const String _storageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_apiKey.isEmpty ||
      _appId.isEmpty ||
      _projectId.isEmpty ||
      _authDomain.isEmpty) {
    runApp(const _MissingConfigApp());
    return;
  }

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _senderId,
      projectId: _projectId,
      authDomain: _authDomain,
      storageBucket: _storageBucket,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pinjam.In RT',
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.settings_outlined,
                  size: 48,
                  color: AppTheme.primaryGreen,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Konfigurasi Firebase belum diisi',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Jalankan aplikasi dengan file config Firebase:',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const SelectableText(
                    'flutter run -d chrome '
                    '--dart-define-from-file=config/firebase.dev.json',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Salin config/firebase.example.json menjadi '
                  'config/firebase.dev.json, lalu isi dengan data '
                  'project Firebase kamu sendiri.',
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
