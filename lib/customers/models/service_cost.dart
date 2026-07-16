class ServiceCost {
  final int? id;
  final int serviceId;
  final int? materialId;
  final int? quantity;
  final double? price;
  final int? sellerId;
  final DateTime createdAt;
  final String? materialName;
  final String? sellerName;
  final String? serviceName;
  final String? customerName;

  const ServiceCost({
    this.id,
    required this.serviceId,
    this.materialId,
    this.quantity,
    this.price,
    this.sellerId,
    required this.createdAt,
    this.materialName,
    this.sellerName,
    this.serviceName,
    this.customerName,
  });

  double get subtotal {
    if (price == null) return 0;
    return (quantity ?? 1) * price!;
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'service_id': serviceId,
      'material_id': materialId,
      'quantity': quantity,
      'price': price,
      'seller_id': sellerId,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory ServiceCost.fromMap(Map<String, dynamic> map) {
    return ServiceCost(
      id: map['id'] as int?,
      serviceId: map['service_id'] as int,
      materialId: map['material_id'] as int?,
      quantity: map['quantity'] as int?,
      price: (map['price'] as num?)?.toDouble(),
      sellerId: map['seller_id'] as int?,
      createdAt: DateTime.parse(map['created_at'] as String),
      materialName: map['material_name'] as String?,
      sellerName: map['seller_name'] as String?,
      serviceName: map['service_name'] as String?,
      customerName: map['customer_name'] as String?,
    );
  }
}
