import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/skill_goal.dart';

/// Lapisan penyimpanan lokal berbasis SharedPreferences.
///
/// Daftar target disimpan sebagai satu string JSON pada key [_goalsKey].
class StorageService {
  StorageService(this._prefs);

  static const String _goalsKey = 'skilltrack_goals';
  static const String _nameKey = 'skilltrack_user_name';
  static const String defaultUserName = 'Jibril';

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  /// Membaca seluruh target dari penyimpanan. Mengembalikan list kosong
  /// jika belum ada data atau data rusak.
  List<SkillGoal> loadGoals() {
    final raw = _prefs.getString(_goalsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SkillGoal.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Menyimpan seluruh target ke penyimpanan.
  Future<bool> saveGoals(List<SkillGoal> goals) {
    final encoded = jsonEncode(goals.map((g) => g.toMap()).toList());
    return _prefs.setString(_goalsKey, encoded);
  }

  String loadUserName() => _prefs.getString(_nameKey) ?? defaultUserName;

  Future<bool> saveUserName(String name) => _prefs.setString(_nameKey, name);
}
