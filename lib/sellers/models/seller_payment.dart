class SellerPayment {
  final int? id;
  final int sellerId;
  final int? customerId;
  final double amount;
  final DateTime createdAt;
  final String? customerName;

  const SellerPayment({
    this.id,
    required this.sellerId,
    this.customerId,
    required this.amount,
    required this.createdAt,
    this.customerName,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'seller_id': sellerId,
      'customer_id': customerId,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory SellerPayment.fromMap(Map<String, dynamic> map) {
    return SellerPayment(
      id: map['id'] as int?,
      sellerId: map['seller_id'] as int,
      customerId: map['customer_id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      customerName: map['customer_name'] as String?,
    );
  }
}
