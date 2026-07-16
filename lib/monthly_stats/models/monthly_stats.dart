class MonthlyStats {
  final int year;
  final int month;

  final double generalCosts;
  final double servicesPrices;
  final double paymentsReceived;
  final double serviceCosts;
  final double sellerPayments;

  final double totalServicesPrices;
  final double totalPaymentsReceived;
  final double totalServiceCosts;
  final double totalSellerPayments;
  final double totalGeneralCosts;

  const MonthlyStats({
    required this.year,
    required this.month,
    required this.generalCosts,
    required this.servicesPrices,
    required this.paymentsReceived,
    required this.serviceCosts,
    required this.sellerPayments,
    required this.totalServicesPrices,
    required this.totalPaymentsReceived,
    required this.totalServiceCosts,
    required this.totalSellerPayments,
    required this.totalGeneralCosts,
  });

  double get remainingServices => totalServicesPrices - totalPaymentsReceived;
  double get remainingSellers => totalServiceCosts - totalSellerPayments;
  double get moneyGot => paymentsReceived;
  double get moneyPaid => generalCosts + sellerPayments;
  double get moneyShouldHave =>
      totalPaymentsReceived - totalSellerPayments - totalGeneralCosts;
}
