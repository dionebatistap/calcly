class HistoryEntry {
  const HistoryEntry({
    this.id,
    required this.expression,
    required this.result,
    required this.createdAt,
  });

  final int? id;
  final String expression;
  final String result;
  final DateTime createdAt;

  factory HistoryEntry.fromMap(Map<String, Object?> m) => HistoryEntry(
    id: m['id'] as int?,
    expression: m['expression'] as String,
    result: m['result'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'expression': expression,
    'result': result,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  HistoryEntry copyWith({int? id}) => HistoryEntry(
    id: id ?? this.id,
    expression: expression,
    result: result,
    createdAt: createdAt,
  );
}
