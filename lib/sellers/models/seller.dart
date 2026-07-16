class Seller {
  final int? id;
  final String name;
  final String? address;
  final String? notes;

  const Seller({
    this.id,
    required this.name,
    this.address,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'address': address,
      'notes': notes,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Seller.fromMap(Map<String, dynamic> map) {
    return Seller(
      id: map['id'] as int?,
      name: map['name'] as String,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
    );
  }

  Seller copyWith({
    int? id,
    String? name,
    String? address,
    String? notes,
  }) {
    return Seller(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      notes: notes ?? this.notes,
    );
  }
}
