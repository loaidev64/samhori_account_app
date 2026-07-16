class Service {
  final int? id;
  final int customerId;
  final String name;
  final String? description;
  final double? price;
  final double firstPayment;
  final double percentage;
  final DateTime createdAt;

  const Service({
    this.id,
    required this.customerId,
    required this.name,
    this.description,
    this.price,
    required this.firstPayment,
    this.percentage = 40,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'customer_id': customerId,
      'name': name,
      'description': description,
      'price': price ?? 0,
      'first_payment': firstPayment,
      'percentage': percentage,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      id: map['id'] as int?,
      customerId: map['customer_id'] as int,
      name: map['name'] as String,
      description: map['description'] as String?,
      price: (map['price'] as num?)?.toDouble(),
      firstPayment: (map['first_payment'] as num).toDouble(),
      percentage: (map['percentage'] as num?)?.toDouble() ?? 40,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Service copyWith({
    int? id,
    int? customerId,
    String? name,
    String? description,
    double? price,
    double? firstPayment,
    double? percentage,
    DateTime? createdAt,
  }) {
    return Service(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      firstPayment: firstPayment ?? this.firstPayment,
      percentage: percentage ?? this.percentage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
