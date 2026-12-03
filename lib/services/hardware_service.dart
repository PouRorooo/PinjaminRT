import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class HardwareService {
  static final HardwareService instance = HardwareService._();
  HardwareService._();

  final ImagePicker _picker = ImagePicker();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _notificationsInitialized = false;

  Future<void> initNotifications() async {
    if (_notificationsInitialized) return;
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _notificationsPlugin.initialize(initSettings);

      final androidImpl =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
      _notificationsInitialized = true;
    } catch (_) {
      // Aman diabaikan pada lingkungan tanpa platform channel aktif
    }
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await initNotifications();
      const androidDetails = AndroidNotificationDetails(
        'pinjam_rt_reminders',
        'Pengingat Pinjam.In RT',
        channelDescription: 'Notifikasi persetujuan dan pengingat H-1 barang RT',
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);
      await _notificationsPlugin.show(id, title, body, details);
    } catch (_) {
      // Tetap berjalan mulus meski di emulator tanpa izin notifikasi
    }
  }

  Future<void> triggerHapticSuccess() async {
    await HapticFeedback.mediumImpact();
  }

  Future<void> triggerHapticLight() async {
    await HapticFeedback.lightImpact();
  }

  /// Mengambil foto kondisi barang dari kamera (atau galeri sebagai fallback).
  /// Gambar dikompresi (imageQuality: 70, maxWidth: 1080) dan disimpan lokal.
  Future<String?> pickAndSaveConditionPhoto({
    required ImageSource source,
    required String prefix,
  }) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1080,
      );
      if (picked == null) return null;

      final dir = await getApplicationDocumentsDirectory();
      final photosDir = Directory('${dir.path}/condition_photos');
      if (!await photosDir.exists()) {
        await photosDir.create(recursive: true);
      }

      final fileName =
          '${prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = await File(picked.path).copy('${photosDir.path}/$fileName');
      await triggerHapticSuccess();
      return savedFile.path;
    } catch (_) {
      return null;
    }
  }

  /// Membagikan rincian peminjaman melalui share sheet Android (WhatsApp, dll.)
  /// dengan fallback otomatis ke clipboard jika share sheet gagal.
  Future<void> shareLoanDetails(
    BuildContext context, {
    required String text,
  }) async {
    try {
      await Share.share(text, subject: 'Rincian Peminjaman Pinjam.In RT');
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Share sheet tidak tersedia. Rincian pinjaman disalin ke clipboard.',
            ),
          ),
        );
      }
    }
  }
}
