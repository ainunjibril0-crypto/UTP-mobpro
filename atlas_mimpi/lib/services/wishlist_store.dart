import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../models/wish.dart';

/// Mengelola daftar destinasi impian + menyimpannya ke Local Storage
/// (SharedPreferences). Setiap entri disimpan sebagai string JSON di dalam
/// satu `List<String>` dengan key [_key].
class WishlistController extends ChangeNotifier {
  static const _key = 'atlas_mimpi_wishlist_v1';

  final List<Wish> _items = [];

  List<Wish> get items => List.unmodifiable(_items);
  int get visitedCount => _items.where((w) => w.visited).length;

  bool contains(String code) => _items.any((w) => w.country.code == code);

  Wish? find(String code) {
    for (final w in _items) {
      if (w.country.code == code) return w;
    }
    return null;
  }

  /// Dipanggil sekali saat aplikasi dibuka.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const <String>[];
    _items.clear();
    for (final s in raw) {
      try {
        _items.add(Wish.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {
        // Lewati entri yang rusak agar aplikasi tidak crash.
      }
    }
    notifyListeners();
  }

  Future<void> add(Country c) async {
    if (contains(c.code)) return;
    _items.insert(0, Wish(country: c, addedAt: DateTime.now()));
    await _save();
  }

  Future<void> restore(Wish w, int index) async {
    if (contains(w.country.code)) return;
    _items.insert(index.clamp(0, _items.length), w);
    await _save();
  }

  Future<void> remove(String code) async {
    _items.removeWhere((w) => w.country.code == code);
    await _save();
  }

  Future<void> toggle(Country c) async {
    contains(c.code) ? await remove(c.code) : await add(c);
  }

  Future<void> update(String code, {String? note, bool? visited}) async {
    final i = _items.indexWhere((w) => w.country.code == code);
    if (i == -1) return;
    _items[i] = _items[i].copyWith(note: note, visited: visited);
    await _save();
  }

  Future<void> _save() async {
    notifyListeners(); // UI langsung diperbarui, simpan berjalan di belakang
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _items.map((w) => jsonEncode(w.toJson())).toList(),
    );
  }
}

/// Satu instance yang dipakai di seluruh aplikasi.
final WishlistController wishlistController = WishlistController();
