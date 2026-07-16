class MaterialItem {
  final int? id;
  final String name;
  final String? description;
  final double price;

  const MaterialItem({
    this.id,
    required this.name,
    this.description,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'description': description,
      'price': price,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory MaterialItem.fromMap(Map<String, dynamic> map) {
    return MaterialItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      price: (map['price'] as num).toDouble(),
    );
  }

  MaterialItem copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
  }) {
    return MaterialItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
    );
  }
}
