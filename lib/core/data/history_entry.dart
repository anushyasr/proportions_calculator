/// One stored calculation: the inputs of a tool, never formatted text.
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.toolId,
    required this.createdAt,
    required this.form,
    this.saved = false,
    this.name,
  });

  static const int schema = 1;
  static const int maxNameLength = 40;

  final String id;
  final String toolId;

  /// UTC.
  final DateTime createdAt;
  final Map<String, Object?> form;
  final bool saved;

  /// Saved entries only.
  final String? name;

  /// `null` when [json] is not a usable entry.
  static HistoryEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final toolId = json['toolId'];
    final created = json['createdAt'];
    final form = json['form'];
    final version = json['schema'] ?? schema;
    if (id is! String || toolId is! String || created is! String) return null;
    if (form is! Map || version != schema) return null;
    final at = DateTime.tryParse(created);
    if (at == null) return null;
    final saved = json['saved'] == true;
    final name = json['name'];
    return HistoryEntry(
      id: id,
      toolId: toolId,
      createdAt: at.toUtc(),
      form: {for (final e in form.entries) '${e.key}': e.value},
      saved: saved,
      name: saved && name is String ? cleanName(name) : null,
    );
  }

  /// Trimmed and cut to [maxNameLength]; `null` when empty.
  static String? cleanName(String? name) {
    final t = name?.trim() ?? '';
    if (t.isEmpty) return null;
    return t.length > maxNameLength ? t.substring(0, maxNameLength) : t;
  }

  Map<String, Object?> toJson() => {
    'schema': schema,
    'id': id,
    'toolId': toolId,
    'createdAt': createdAt.toIso8601String(),
    'form': form,
    'saved': saved,
    if (name != null) 'name': name,
  };
}
