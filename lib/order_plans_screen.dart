import 'package:material_ui/material_ui.dart';
import 'db_helper.dart';
import 'order_plan.dart';

class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  static const Color wingstopGreen = Color(0xFF006938);
  List<OrderPlan> _plans = [];
  bool _isLoading = true;
  String _searchDateQuery = '';

  @override
  void initState() {
    super.initState();
    _loadOrderPlans();
  }

  Future<void> _loadOrderPlans() async {
    try {
      final plans = await DatabaseHelper.instance.getOrderPlans();
      setState(() {
        _plans = plans;
      });
    } catch (e) {
      debugPrint('Error loading order plans: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _queryByDate() async {
    if (_searchDateQuery.trim().isEmpty) {
      _loadOrderPlans();
      return;
    }
    try {
      final plan = await DatabaseHelper.instance.getOrderPlanByDate(_searchDateQuery.trim());
      setState(() {
        _plans = plan != null ? [plan] : [];
      });
    } catch (e) {
      debugPrint('Error querying by date: $e');
    }
  }

  void _confirmDelete(OrderPlan plan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Order Plan'),
        content: Text('Are you sure you want to delete the plan for ${plan.date}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (plan.id != null) {
                await DatabaseHelper.instance.deleteOrderPlan(plan.id!);
              }
              if (mounted) {
                Navigator.pop(context);
                _loadOrderPlans();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ORDER PLANS HISTORY',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        backgroundColor: wingstopGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Query by Date (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search, color: wingstopGreen),
                    ),
                    onChanged: (val) {
                      _searchDateQuery = val;
                    },
                    onSubmitted: (_) => _queryByDate(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: wingstopGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  onPressed: _queryByDate,
                  child: const Text('Search'),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.refresh, color: wingstopGreen),
                  onPressed: () {
                    _searchDateQuery = '';
                    _loadOrderPlans();
                  },
                  tooltip: 'Reset List',
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: wingstopGreen))
                : _plans.isEmpty
                    ? const Center(
                        child: Text(
                          'No order plans found.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _plans.length,
                        itemBuilder: (context, index) {
                          final plan = _plans[index];
                          final isOverBudget = plan.totalCost > plan.targetCost;
                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: isOverBudget ? Colors.red : const Color(0xFFE0E0E0),
                                width: isOverBudget ? 1.5 : 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Date: ${plan.date}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: wingstopGreen,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _confirmDelete(plan),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Items: ${plan.itemsSummary}',
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Target Budget: \$${plan.targetCost.toStringAsFixed(2)}',
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        'Total Cost: \$${plan.totalCost.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isOverBudget ? Colors.red : wingstopGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
