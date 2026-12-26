import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BlacklistService {
  static const _key = 'album_blacklist';
  Set<String> _blocked = {};
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _blocked = list.cast<String>().toSet();
    }
    _loaded = true;
  }

  Future<bool> isBlocked(String albumId) async {
    await _ensureLoaded();
    return _blocked.contains(albumId);
  }

  Set<String> get blockedIds => Set.unmodifiable(_blocked);

  Future<void> block(String albumId) async {
    await _ensureLoaded();
    _blocked.add(albumId);
    await _save();
  }

  Future<void> unblock(String albumId) async {
    await _ensureLoaded();
    _blocked.remove(albumId);
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_blocked.toList()));
  }
}

final blacklistProvider = Provider<BlacklistService>((ref) => BlacklistService());
