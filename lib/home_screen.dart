import 'package:material_ui/material_ui.dart';
import 'item.dart';
import 'db_helper.dart';
import 'order_plan.dart';
import 'manage_items_screen.dart';
import 'order_plans_screen.dart';
import 'checkout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color wingstopGreen = Color(0xFF006938);
  List<Item> _menuItems = [];
  final List<Item> _cart = [];
  bool _isLoading = true;

  // Daily budget & Date planning
  double _targetCost = 30.00;
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _budgetController = TextEditingController(text: '30.00');

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final items = await DatabaseHelper.instance.getItems();
      setState(() {
        _menuItems = items;
      });
    } catch (e) {
      debugPrint('Error loading menu: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  double get _currentCartTotal {
    return _cart.fold(0.0, (sum, item) => sum + item.cost);
  }

  void _addToCart(Item item) {
    final newTotal = _currentCartTotal + item.cost;
    if (newTotal > _targetCost) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot add item: Total cost exceeds daily target cost!'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    setState(() {
      _cart.add(item);
    });
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.name} added to plan!'),
          backgroundColor: wingstopGreen,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: wingstopGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveOrderPlan() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add items to your plan first!'), backgroundColor: Colors.orange),
      );
      return;
    }

    final dateStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    final summary = _cart.map((e) => '${e.name} (\$${e.cost.toStringAsFixed(2)})').join(', ');

    final plan = OrderPlan(
      date: dateStr,
      targetCost: _targetCost,
      totalCost: _currentCartTotal,
      itemsSummary: summary,
    );

    try {
      await DatabaseHelper.instance.insertOrderPlan(plan);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order Plan saved successfully!'), backgroundColor: wingstopGreen),
        );
      }
    } catch (e) {
      debugPrint('Error saving order plan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatted = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    final isOverBudget = _currentCartTotal > _targetCost;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WINGSTOP MEAL PLANNER',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1, fontSize: 18),
        ),
        backgroundColor: wingstopGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.restaurant),
            tooltip: 'Manage Menu Items',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManageItemsScreen()),
              );
              _loadMenu();
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Order Plans History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OrderPlansScreen()),
              );
            },
          ),
          IconButton(
            icon: Badge(
              label: Text('${_cart.length}'),
              isLabelVisible: _cart.isNotEmpty,
              backgroundColor: Colors.white,
              textColor: wingstopGreen,
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CheckoutScreen(
                    cartItems: _cart,
                    onClearCart: () {
                      setState(() {
                        _cart.clear();
                      });
                    },
                  ),
                ),
              );
              setState(() {});
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: wingstopGreen))
          : Column(
              children: [
                // Budget & Date Picker Header Card
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: wingstopGreen,
                                side: const BorderSide(color: wingstopGreen),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              icon: const Icon(Icons.calendar_today),
                              label: Text('Date: $dateFormatted', style: const TextStyle(fontSize: 16)),
                              onPressed: _pickDate,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _budgetController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Daily Budget Target (\$)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              onChanged: (val) {
                                setState(() {
                                  _targetCost = double.tryParse(val) ?? 30.00;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Plan Total: \$${_currentCartTotal.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isOverBudget ? Colors.red : wingstopGreen,
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: wingstopGreen,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.save),
                            label: const Text('Save Order Plan'),
                            onPressed: _saveOrderPlan,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Menu Items List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) {
                      final item = _menuItems[index];
                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B261B),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: wingstopGreen.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '\$${item.cost.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: wingstopGreen,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle,
                                      color: wingstopGreen,
                                      size: 32,
                                    ),
                                    onPressed: () => _addToCart(item),
                                    tooltip: 'Add to plan',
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
