class Exercise {
  final int? id;
  final String name;
  final String day;
  final String? notes;
  final int orderIndex;

  Exercise({
    this.id,
    required this.name,
    required this.day,
    this.notes,
    this.orderIndex = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'day': day,
      'notes': notes,
      'order_index': orderIndex,
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as int?,
      name: map['name'] as String,
      day: map['day'] as String,
      notes: map['notes'] as String?,
      orderIndex: map['order_index'] as int? ?? 0,
    );
  }

  Exercise copyWith({
    int? id,
    String? name,
    String? day,
    String? notes,
    int? orderIndex,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      day: day ?? this.day,
      notes: notes ?? this.notes,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }
}