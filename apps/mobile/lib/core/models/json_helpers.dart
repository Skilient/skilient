import 'dart:convert';

/// Helpers for parsing Proto3 canonical JSON (camelCase) and embedded JSON
/// documents (`*_json`, often snake_case) without throwing on omitted fields.

Object? readField(Map<String, dynamic> json, String camel, [String? snake]) {
  if (json.containsKey(camel)) return json[camel];
  if (snake != null && json.containsKey(snake)) return json[snake];
  return null;
}

String readString(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
  String fallback = '',
}) {
  final v = readField(json, camel, snake);
  if (v == null) return fallback;
  if (v is String) return v;
  return v.toString();
}

String? readNullableString(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
}) {
  final v = readField(json, camel, snake);
  if (v == null) return null;
  final s = v is String ? v : v.toString();
  return s.isEmpty ? null : s;
}

int readInt(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
  int fallback = 0,
}) {
  final v = readField(json, camel, snake);
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

int? readNullableInt(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
}) {
  final v = readField(json, camel, snake);
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

double readDouble(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
  double fallback = 0.0,
}) {
  final v = readField(json, camel, snake);
  if (v == null) return fallback;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

double? readNullableDouble(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
}) {
  final v = readField(json, camel, snake);
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

bool readBool(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
  bool fallback = false,
}) {
  final v = readField(json, camel, snake);
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is String) return v.toLowerCase() == 'true';
  if (v is num) return v != 0;
  return fallback;
}

List<String> readStringList(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
}) {
  final v = readField(json, camel, snake);
  if (v is! List) return const [];
  return v.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
}

List<Map<String, dynamic>> readMapList(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
}) {
  final v = readField(json, camel, snake);
  if (v is! List) return const [];
  return v.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
}

Map<String, dynamic>? readMap(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
}) {
  final v = readField(json, camel, snake);
  if (v is Map) return Map<String, dynamic>.from(v);
  return null;
}

Map<String, dynamic>? decodeJsonString(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
  } catch (_) {}
  return null;
}

DateTime? readDateTime(
  Map<String, dynamic> json,
  String camel, {
  String? snake,
}) {
  final raw = readNullableString(json, camel, snake: snake);
  if (raw == null) return null;
  return DateTime.tryParse(raw);
}
