class Payment {
  final int? id;
  final int serviceId;
  final double amount;
  final DateTime createdAt;

  const Payment({
    this.id,
    required this.serviceId,
    required this.amount,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'service_id': serviceId,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'] as int?,
      serviceId: map['service_id'] as int,
      amount: (map['amount'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
