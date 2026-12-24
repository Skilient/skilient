import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/events_models.dart';
import '../models/profile_models.dart';

/// Persistent offline cache for QR tickets, per-thread chat drafts,
/// cached Verified CV & Record snapshots, and theme preference.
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
  Future<void> clearUserData() async {
    final prefs = await _prefs;
    await prefs.remove(_ticketsKey);
    await prefs.remove(_cvKey);
    await prefs.remove(_recordKey);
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
  Future<void> clearUserData() async {
    _tickets.clear();
    _drafts.clear();
    _cv = null;
    _recordEntries = [];
  }
}
