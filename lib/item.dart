class Item {
  final int? id;
  final String name;
  final double cost;

  const Item({
    this.id,
    required this.name,
    required this.cost,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'cost': cost,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as int?,
      name: map['name'] as String,
      cost: (map['cost'] as num).toDouble(),
    );
  }
}
