import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaCtrl;
  late TextEditingController _waCtrl;
  late TextEditingController _alamatCtrl;
  late TextEditingController _rtCtrl;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().currentUser!;
    _namaCtrl = TextEditingController(text: user.nama);
    _waCtrl = TextEditingController(text: user.nomorWhatsApp);
    _alamatCtrl = TextEditingController(text: user.alamat);
    _rtCtrl = TextEditingController(text: user.rt);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _waCtrl.dispose();
    _alamatCtrl.dispose();
    _rtCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _namaCtrl,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _waCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor WhatsApp'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _alamatCtrl,
              decoration: const InputDecoration(labelText: 'Alamat'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _rtCtrl,
              decoration: const InputDecoration(labelText: 'RT / RW'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                await context.read<AppState>().updateProfile(
                      nama: _namaCtrl.text,
                      nomorWhatsApp: _waCtrl.text,
                      alamat: _alamatCtrl.text,
                      rt: _rtCtrl.text,
                    );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profil berhasil diperbarui.')),
                );
                Navigator.pop(context);
              },
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}
