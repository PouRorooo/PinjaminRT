import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item_model.dart';
import '../models/loan_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static const _usersKey = 'pinjam_rt_users_v1';
  static const _itemsKey = 'pinjam_rt_items_v1';
  static const _loansKey = 'pinjam_rt_loans_v1';
  static const _notificationsKey = 'pinjam_rt_notifications_v1';
  static const _currentUserIdKey = 'pinjam_rt_current_user_id_v1';

  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  Future<void> setCurrentUserId(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (userId == null) {
      await prefs.remove(_currentUserIdKey);
    } else {
      await prefs.setString(_currentUserIdKey, userId);
    }
  }

  Future<List<UserModel>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<ItemModel>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_itemsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveItems(List<ItemModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _itemsKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<LoanModel>> loadLoans() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_loansKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => LoanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveLoans(List<LoanModel> loans) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _loansKey,
      jsonEncode(loans.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<NotificationModel>> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notificationsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveNotifications(List<NotificationModel> notifications) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _notificationsKey,
      jsonEncode(notifications.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
