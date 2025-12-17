class FeeHead {
  final int? id;
  final String name;

  FeeHead({
    this.id,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory FeeHead.fromMap(Map<String, dynamic> map) {
    return FeeHead(
      id: map['id'] as int?,
      name: map['name'] as String,
    );
  }
}
