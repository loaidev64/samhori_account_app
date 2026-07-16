class Customer {
  final int? id;
  final String name;
  final String? address;
  final String? notes;

  const Customer({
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

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as int?,
      name: map['name'] as String,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
    );
  }

  Customer copyWith({int? id, String? name, String? address, String? notes}) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      notes: notes ?? this.notes,
    );
  }
}
