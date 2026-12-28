import 'dart:convert';

/// Community, credentials and ranking send some pages as one JSON document in a string field. These read one without
/// ever throwing on a field that is missing or of another kind.
typedef Json = Map<String, Object?>;

/// The document in [text]; empty when there is none.
Json jsonDoc(String text) {
  final value = text.isEmpty ? null : jsonDecode(text);
  return value is Map<String, Object?> ? value : const {};
}

/// The list in [text], for a reply that is one.
List<Json> jsonDocs(String text) => _objects(text.isEmpty ? null : jsonDecode(text));

List<Json> _objects(Object? value) => value is List
    ? [
        for (final item in value)
          if (item is Map<String, Object?>) item,
      ]
    : const [];

extension JsonFields on Json {
  /// Empty when the field is missing.
  String text(String key) => this[key] == null ? '' : '${this[key]}';

  num number(String key) => switch (this[key]) {
    final num n => n,
    final String s => num.tryParse(s) ?? 0,
    _ => 0,
  };

  int whole(String key) => number(key).toInt();
  bool flag(String key) => this[key] == true;
  Json object(String key) => maybe(key) ?? const {};
  Json? maybe(String key) => switch (this[key]) {
    final Json o => o,
    _ => null,
  };
  List<Json> objects(String key) => _objects(this[key]);
  List<String> texts(String key) => switch (this[key]) {
    final List<Object?> list => [for (final item in list) '$item'],
    _ => const [],
  };
  DateTime? time(String key) => DateTime.tryParse(text(key));
}
