class FeePaymentItem {
  final int? id;
  final int paymentId;
  final int feeHeadId;
  final double amount;

  FeePaymentItem({
    this.id,
    required this.paymentId,
    required this.feeHeadId,
    required this.amount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'payment_id': paymentId,
      'fee_head_id': feeHeadId,
      'amount': amount,
    };
  }

  factory FeePaymentItem.fromMap(Map<String, dynamic> map) {
    return FeePaymentItem(
      id: map['id'] as int?,
      paymentId: map['payment_id'] as int,
      feeHeadId: map['fee_head_id'] as int,
      amount: (map['amount'] as num).toDouble(),
    );
  }
}
