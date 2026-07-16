class GeneralCost {
  final int? id;
  final String name;
  final String? notes;
  final double cost;
  final String createdAt;

  const GeneralCost({
    this.id,
    required this.name,
    this.notes,
    required this.cost,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'notes': notes,
      'cost': cost,
      'created_at': createdAt,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory GeneralCost.fromMap(Map<String, dynamic> map) {
    return GeneralCost(
      id: map['id'] as int?,
      name: map['name'] as String,
      notes: map['notes'] as String?,
      cost: (map['cost'] as num).toDouble(),
      createdAt: map['created_at'] as String,
    );
  }

  GeneralCost copyWith({
    int? id,
    String? name,
    String? notes,
    double? cost,
    String? createdAt,
  }) {
    return GeneralCost(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      cost: cost ?? this.cost,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
