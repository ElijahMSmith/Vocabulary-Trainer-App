class TermSet {
  final int id;
  String name;

  TermSet({required this.id, required this.name});

  TermSet.fromQueryResult(Map<String, Object?> row)
      : id = row['id'] as int,
        name = row['name'] as String;

  Map<String, Object> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  @override
  bool operator ==(Object other) => other is TermSet && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'TermSet($id: $name)';
}
