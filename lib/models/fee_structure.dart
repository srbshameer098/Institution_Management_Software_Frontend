class FeeStructure {
  final int? id;
  final int classId;     // FK -> classes.id
  final int feeHeadId;   // FK -> fee_heads.id
  final double amount;

  FeeStructure({
    this.id,
    required this.classId,
    required this.feeHeadId,
    required this.amount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'fee_head_id': feeHeadId,
      'amount': amount,
    };
  }

  factory FeeStructure.fromMap(Map<String, dynamic> map) {
    return FeeStructure(
      id: map['id'] as int?,
      classId: map['class_id'] as int,
      feeHeadId: map['fee_head_id'] as int,
      amount: (map['amount'] as num).toDouble(),
    );
  }
}
