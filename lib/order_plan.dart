class OrderPlan {
  final int? id;
  final String date;
  final double targetCost;
  final double totalCost;
  final String itemsSummary;

  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCost,
    required this.totalCost,
    required this.itemsSummary,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date': date,
      'target_cost': targetCost,
      'total_cost': totalCost,
      'items_summary': itemsSummary,
    };
  }

  factory OrderPlan.fromMap(Map<String, dynamic> map) {
    return OrderPlan(
      id: map['id'] as int?,
      date: map['date'] as String,
      targetCost: (map['target_cost'] as num).toDouble(),
      totalCost: (map['total_cost'] as num).toDouble(),
      itemsSummary: map['items_summary'] as String,
    );
  }
}
