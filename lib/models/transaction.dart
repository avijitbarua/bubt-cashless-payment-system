class Transaction {
  final int id;
  final String userId;
  final String saleId;
  final String type;
  final double amount;
  final int? productId;
  final String timestamp;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.saleId,
    this.productId,
    required this.timestamp,
  });

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      userId: map['user_id'],
      type: map['type'],
      amount: map['amount'],
      saleId: map['sale_id'] ?? 'Cafeteria', // Default to 'Cafeteria' if not present
      productId: map['product_id'],
      timestamp: map['timestamp'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'amount': amount,
      'sale_id': saleId,
      'product_id': productId,
      'timestamp': timestamp,
    };
  }
}