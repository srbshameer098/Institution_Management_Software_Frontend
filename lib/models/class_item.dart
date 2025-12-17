class ClassItem {
  final int? id;
  final String name;
  final String? section;

  ClassItem({
    this.id,
    required this.name,
    this.section,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'section': section,
    };
  }

  factory ClassItem.fromMap(Map<String, dynamic> map) {
    return ClassItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      section: map['section'] as String?,
    );
  }
}
