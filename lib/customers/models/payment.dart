class Payment {
  final int? id;
  final int serviceId;
  final double amount;
  final bool isFirstPayment;
  final DateTime createdAt;

  const Payment({
    this.id,
    required this.serviceId,
    required this.amount,
    this.isFirstPayment = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'service_id': serviceId,
      'amount': amount,
      'is_first_payment': isFirstPayment ? 1 : 0,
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
      isFirstPayment: (map['is_first_payment'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Payment copyWith({
    int? id,
    int? serviceId,
    double? amount,
    bool? isFirstPayment,
    DateTime? createdAt,
  }) {
    return Payment(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      amount: amount ?? this.amount,
      isFirstPayment: isFirstPayment ?? this.isFirstPayment,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
