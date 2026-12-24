import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/events_models.dart';
import '../models/profile_models.dart';

final _deviceHashRe = RegExp(r'^[0-9a-f]{64}$');

String _generateRandomHex64() {
  final rng = Random.secure();
  final buf = StringBuffer();
  for (var i = 0; i < 32; i++) {
    buf.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buf.toString();
}

/// Persistent offline cache for QR tickets, per-thread chat drafts,
/// cached Verified CV & Record snapshots, device hash, pending OAuth PKCE state,
/// and theme preference.
abstract class OfflineCache {
  Future<List<EventTicket>> getTickets();
  Future<void> saveTickets(List<EventTicket> tickets);
  Future<void> upsertTicket(EventTicket ticket);

  Future<String?> getChatDraft(String threadId);
  Future<void> saveChatDraft(String threadId, String text);
  Future<void> clearChatDraft(String threadId);
  Future<Map<String, String>> getAllChatDrafts();

  Future<VerifiedCvSummary?> getCachedCv();
  Future<void> saveCachedCv(VerifiedCvSummary cv);

  Future<List<RecordEntry>> getCachedRecordEntries();
  Future<void> saveCachedRecordEntries(List<RecordEntry> entries);

  Future<ThemeMode?> getThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);

  /// Stable 64-char lowercase hex device identifier persisted per app install
  /// (required by `identity/SignInPassword`, `SignInWithCode`, `SignInWithGoogle`).
  Future<String> getOrCreateDeviceHash();

  /// Crash-safe storage for pending Google OAuth PKCE `{codeVerifier, state, agreementVersion}`.
  Future<Map<String, dynamic>?> getPendingGoogleAuth();
  Future<void> savePendingGoogleAuth(Map<String, dynamic> payload);
  Future<void> clearPendingGoogleAuth();

  Future<void> clearUserData();
}

class SharedPreferencesOfflineCache implements OfflineCache {
  SharedPreferencesOfflineCache([Future<SharedPreferences>? prefsFuture])
      : _prefsFuture = prefsFuture ?? SharedPreferences.getInstance();

  static const _ticketsKey = 'skl_offline_tickets_v1';
  static const _draftsPrefix = 'skl_chat_draft_v1_';
  static const _cvKey = 'skl_cached_cv_v1';
  static const _recordKey = 'skl_cached_record_v1';
  static const _themeKey = 'skl_theme_mode_v1';
  static const _deviceHashKey = 'skl_device_hash_v1';
  static const _pendingGoogleAuthKey = 'skl_pending_google_auth_v1';

  final Future<SharedPreferences> _prefsFuture;

  Future<SharedPreferences> get _prefs => _prefsFuture;

  @override
  Future<List<EventTicket>> getTickets() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_ticketsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return list
          .whereType<Map>()
          .map((m) => EventTicket.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveTickets(List<EventTicket> tickets) async {
    final prefs = await _prefs;
    // Keep up to 25 most recent tickets offline.
    final capped = tickets.take(25).map((t) => t.toJson()).toList();
    await prefs.setString(_ticketsKey, jsonEncode(capped));
  }

  @override
  Future<void> upsertTicket(EventTicket ticket) async {
    final current = List<EventTicket>.from(await getTickets());
    current.removeWhere((t) => t.registrationId == ticket.registrationId);
    current.insert(0, ticket);
    await saveTickets(current);
  }

  @override
  Future<String?> getChatDraft(String threadId) async {
    final prefs = await _prefs;
    final text = prefs.getString('$_draftsPrefix$threadId');
    return (text == null || text.isEmpty) ? null : text;
  }

  @override
  Future<void> saveChatDraft(String threadId, String text) async {
    final prefs = await _prefs;
    if (text.trim().isEmpty) {
      await prefs.remove('$_draftsPrefix$threadId');
    } else {
      await prefs.setString('$_draftsPrefix$threadId', text);
    }
  }

  @override
  Future<void> clearChatDraft(String threadId) async {
    final prefs = await _prefs;
    await prefs.remove('$_draftsPrefix$threadId');
  }

  @override
  Future<Map<String, String>> getAllChatDrafts() async {
    final prefs = await _prefs;
    final result = <String, String>{};
    for (final key in prefs.getKeys()) {
      if (key.startsWith(_draftsPrefix)) {
        final value = prefs.getString(key);
        if (value != null && value.isNotEmpty) {
          result[key.substring(_draftsPrefix.length)] = value;
        }
      }
    }
    return result;
  }

  @override
  Future<VerifiedCvSummary?> getCachedCv() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_cvKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return VerifiedCvSummary.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveCachedCv(VerifiedCvSummary cv) async {
    final prefs = await _prefs;
    await prefs.setString(_cvKey, jsonEncode(cv.toJson()));
  }

  @override
  Future<List<RecordEntry>> getCachedRecordEntries() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_recordKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => RecordEntry.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveCachedRecordEntries(List<RecordEntry> entries) async {
    final prefs = await _prefs;
    await prefs.setString(
      _recordKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<ThemeMode?> getThemeMode() async {
    final prefs = await _prefs;
    switch (prefs.getString(_themeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return null;
    }
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _prefs;
    await prefs.setString(_themeKey, mode.name);
  }

  @override
  Future<String> getOrCreateDeviceHash() async {
    final prefs = await _prefs;
    final existing = prefs.getString(_deviceHashKey);
    if (existing != null && _deviceHashRe.hasMatch(existing)) {
      return existing;
    }
    final fresh = _generateRandomHex64();
    await prefs.setString(_deviceHashKey, fresh);
    return fresh;
  }

  @override
  Future<Map<String, dynamic>?> getPendingGoogleAuth() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_pendingGoogleAuthKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  @override
  Future<void> savePendingGoogleAuth(Map<String, dynamic> payload) async {
    final prefs = await _prefs;
    await prefs.setString(_pendingGoogleAuthKey, jsonEncode(payload));
  }

  @override
  Future<void> clearPendingGoogleAuth() async {
    final prefs = await _prefs;
    await prefs.remove(_pendingGoogleAuthKey);
  }

  @override
  Future<void> clearUserData() async {
    final prefs = await _prefs;
    await prefs.remove(_ticketsKey);
    await prefs.remove(_cvKey);
    await prefs.remove(_recordKey);
    await prefs.remove(_pendingGoogleAuthKey);
    final keys = prefs.getKeys().where((k) => k.startsWith(_draftsPrefix)).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}

/// Fast in-memory offline cache for unit & widget tests.
class MemoryOfflineCache implements OfflineCache {
  final List<EventTicket> _tickets = [];
  final Map<String, String> _drafts = {};
  VerifiedCvSummary? _cv;
  List<RecordEntry> _recordEntries = [];
  ThemeMode? _themeMode;
  String? _deviceHash;
  Map<String, dynamic>? _pendingGoogleAuth;

  @override
  Future<List<EventTicket>> getTickets() async => List.unmodifiable(_tickets);

  @override
  Future<void> saveTickets(List<EventTicket> tickets) async {
    _tickets
      ..clear()
      ..addAll(tickets.take(25));
  }

  @override
  Future<void> upsertTicket(EventTicket ticket) async {
    _tickets.removeWhere((t) => t.registrationId == ticket.registrationId);
    _tickets.insert(0, ticket);
    if (_tickets.length > 25) _tickets.removeLast();
  }

  @override
  Future<String?> getChatDraft(String threadId) async => _drafts[threadId];

  @override
  Future<void> saveChatDraft(String threadId, String text) async {
    if (text.trim().isEmpty) {
      _drafts.remove(threadId);
    } else {
      _drafts[threadId] = text;
    }
  }

  @override
  Future<void> clearChatDraft(String threadId) async {
    _drafts.remove(threadId);
  }

  @override
  Future<Map<String, String>> getAllChatDrafts() async =>
      Map.unmodifiable(_drafts);

  @override
  Future<VerifiedCvSummary?> getCachedCv() async => _cv;

  @override
  Future<void> saveCachedCv(VerifiedCvSummary cv) async {
    _cv = cv;
  }

  @override
  Future<List<RecordEntry>> getCachedRecordEntries() async =>
      List.unmodifiable(_recordEntries);

  @override
  Future<void> saveCachedRecordEntries(List<RecordEntry> entries) async {
    _recordEntries = List.of(entries);
  }

  @override
  Future<ThemeMode?> getThemeMode() async => _themeMode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _themeMode = mode;
  }

  @override
  Future<String> getOrCreateDeviceHash() async {
    final existing = _deviceHash;
    if (existing != null && _deviceHashRe.hasMatch(existing)) {
      return existing;
    }
    final fresh = _generateRandomHex64();
    _deviceHash = fresh;
    return fresh;
  }

  @override
  Future<Map<String, dynamic>?> getPendingGoogleAuth() async =>
      _pendingGoogleAuth == null ? null : Map<String, dynamic>.from(_pendingGoogleAuth!);

  @override
  Future<void> savePendingGoogleAuth(Map<String, dynamic> payload) async {
    _pendingGoogleAuth = Map<String, dynamic>.from(payload);
  }

  @override
  Future<void> clearPendingGoogleAuth() async {
    _pendingGoogleAuth = null;
  }

  @override
  Future<void> clearUserData() async {
    _tickets.clear();
    _drafts.clear();
    _cv = null;
    _recordEntries = [];
    _pendingGoogleAuth = null;
  }
}
