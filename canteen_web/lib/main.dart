import 'package:flutter/material.dart';

void main() {
  runApp(const CampusBitesApp());
}

enum UserRole { student, staff, admin }

enum OrderStatus { placed, preparing, ready, cancelled }

class MenuItem {
  final String id;
  final String name;
  final String category;
  final double price;
  int stock;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
  });
}

class StaffProfile {
  final String id;
  final String name;
  final String department;
  String locationText;
  String statusChip;

  StaffProfile({
    required this.id,
    required this.name,
    required this.department,
    required this.locationText,
    required this.statusChip,
  });
}

class OrderRecord {
  final String id;
  final String studentName;
  final List<String> summaryLines;
  final double total;
  OrderStatus status;

  OrderRecord({
    required this.id,
    required this.studentName,
    required this.summaryLines,
    required this.total,
    required this.status,
  });
}

class CampusBitesApp extends StatelessWidget {
  const CampusBitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const sagePrimary = Color(0xFF4F8A6B);
    const sageSoft = Color(0xFFE5F4EB);
    const sageBg = Color(0xFFF4FAF6);
    const sageBorder = Color(0xFFCDE5D6);
    const forestInk = Color(0xFF1F3B2C);

    return MaterialApp(
      title: 'Campus Bites Canteen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: sagePrimary,
          brightness: Brightness.light,
          surface: sageBg,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: sageBg,
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white.withValues(alpha: 0.90),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: sageBorder),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: sageSoft,
          selectedColor: const Color(0xFFC7E8D4),
          side: const BorderSide(color: sageBorder),
          labelStyle: const TextStyle(color: forestInk, fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
      home: const CanteenHomePage(),
    );
  }
}

class CanteenHomePage extends StatefulWidget {
  const CanteenHomePage({super.key});

  @override
  State<CanteenHomePage> createState() => _CanteenHomePageState();
}

class _CanteenHomePageState extends State<CanteenHomePage> {
  static const Color _sageBar = Color(0xFFE3F2E8);
  static const Color _sageAccent = Color(0xFF3E7B5B);
  static const Color _sageSoft = Color(0xFFDDF0E4);
  static const Color _sageBorder = Color(0xFFC5E1D0);
  static const Color _forestInk = Color(0xFF1F3B2C);
  static const Color _mutedInk = Color(0xFF567363);

  UserRole _role = UserRole.student;
  double _walletBalance = 250.0;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final Map<String, int> _cartQty = {};
  final TextEditingController _locationController =
  TextEditingController(text: 'Main Block - Room 204');
  String _selectedStaffId = 's1';
  String _selectedChip = 'Available';

  final TextEditingController _adminNameCtrl = TextEditingController();
  final TextEditingController _adminPriceCtrl = TextEditingController(text: '35');
  final TextEditingController _adminStockCtrl = TextEditingController(text: '15');
  String _adminCategory = 'Snacks';

  final List<MenuItem> _menu = [
    MenuItem(id: 'm1', name: 'Masala Dosa', category: 'Tiffin', price: 45, stock: 12),
    MenuItem(id: 'm2', name: 'Veg Puff', category: 'Snacks', price: 20, stock: 4),
    MenuItem(id: 'm3', name: 'Paneer Roll', category: 'Meals', price: 65, stock: 8),
    MenuItem(id: 'm4', name: 'Filter Coffee', category: 'Drinks', price: 18, stock: 30),
    MenuItem(id: 'm5', name: 'Curd Rice Bowl', category: 'Meals', price: 50, stock: 10),
  ];

  final List<StaffProfile> _staffList = [
    StaffProfile(
      id: 's1',
      name: 'Prof. Karthik',
      department: 'CSE',
      locationText: 'Main Block - Room 204',
      statusChip: 'Available',
    ),
    StaffProfile(
      id: 's2',
      name: 'Dr. Meena',
      department: 'ECE',
      locationText: 'Lab Complex - Floor 2',
      statusChip: 'In Class',
    ),
  ];

  final List<OrderRecord> _orders = [];

  @override
  void dispose() {
    _locationController.dispose();
    _adminNameCtrl.dispose();
    _adminPriceCtrl.dispose();
    _adminStockCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: _forestInk,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  double get _cartTotal {
    double sum = 0;
    for (final entry in _cartQty.entries) {
      final item = _menu.firstWhere((m) => m.id == entry.key);
      sum += item.price * entry.value;
    }
    return sum;
  }

  int get _cartCount => _cartQty.values.fold(0, (a, b) => a + b);

  void _addToCart(MenuItem item) {
    final current = _cartQty[item.id] ?? 0;
    if (current >= item.stock) {
      _showMsg('No more stock left for ${item.name}');
      return;
    }
    setState(() => _cartQty[item.id] = current + 1);
  }

  void _removeFromCart(String itemId) {
    final current = _cartQty[itemId] ?? 0;
    if (current <= 0) return;
    setState(() {
      if (current == 1) {
        _cartQty.remove(itemId);
      } else {
        _cartQty[itemId] = current - 1;
      }
    });
  }

  void _placeOrder() {
    if (_cartQty.isEmpty) {
      _showMsg('Pick a snack or meal first');
      return;
    }
    final total = _cartTotal;
    if (_walletBalance < total) {
      _showMsg('Low wallet balance — tap Rs 100 to top up');
      return;
    }

    final lines = <String>[];
    setState(() {
      for (final entry in _cartQty.entries) {
        final item = _menu.firstWhere((m) => m.id == entry.key);
        item.stock = (item.stock - entry.value).clamp(0, 999);
        lines.add('${item.name} x${entry.value}');
      }
      _walletBalance -= total;
      _orders.insert(
        0,
        OrderRecord(
          id: 'CB-${101 + _orders.length}',
          studentName: 'Vizhi',
          summaryLines: lines,
          total: total,
          status: OrderStatus.placed,
        ),
      );
      _cartQty.clear();
    });
    _showMsg('Order placed! Stock & wallet updated.');
  }

  void _cancelOrder(OrderRecord order) {
    if (order.status == OrderStatus.cancelled || order.status == OrderStatus.ready) {
      return;
    }
    setState(() {
      order.status = OrderStatus.cancelled;
      _walletBalance += order.total;
      for (final line in order.summaryLines) {
        final parts = line.split(' x');
        if (parts.length == 2) {
          final qty = int.tryParse(parts[1]) ?? 0;
          for (final item in _menu) {
            if (item.name == parts[0]) {
              item.stock += qty;
            }
          }
        }
      }
    });
    _showMsg('${order.id} cancelled — refunded to wallet.');
  }

  void _advanceOrderStatus(OrderRecord order) {
    setState(() {
      if (order.status == OrderStatus.placed) {
        order.status = OrderStatus.preparing;
      } else if (order.status == OrderStatus.preparing) {
        order.status = OrderStatus.ready;
      }
    });
    _showMsg('${order.id} marked as ${order.status.name.toUpperCase()}');
  }

  void _saveStaffLocation() {
    final text = _locationController.text.trim();
    if (text.isEmpty) {
      _showMsg('Type a room or location first');
      return;
    }
    setState(() {
      final staff = _staffList.firstWhere((s) => s.id == _selectedStaffId);
      staff.locationText = text;
      staff.statusChip = _selectedChip;
    });
    _showMsg('Staff status synced for students.');
  }

  void _addNewMenuItem() {
    final name = _adminNameCtrl.text.trim();
    final price = double.tryParse(_adminPriceCtrl.text.trim()) ?? 0;
    final stock = int.tryParse(_adminStockCtrl.text.trim()) ?? 0;
    if (name.isEmpty || price <= 0 || stock <= 0) {
      _showMsg('Enter valid name, price, and stock');
      return;
    }
    setState(() {
      _menu.add(
        MenuItem(
          id: 'm${_menu.length + 1}',
          name: name,
          category: _adminCategory,
          price: price,
          stock: stock,
        ),
      );
      _adminNameCtrl.clear();
    });
    _showMsg('$name added to today\'s menu.');
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return _sageAccent;
      case OrderStatus.preparing:
        return const Color(0xFF9C6B19);
      case OrderStatus.ready:
        return const Color(0xFF237A4B);
      case OrderStatus.cancelled:
        return const Color(0xFFA8383B);
    }
  }

  Widget _buildCollegeBackdrop({required Widget child}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/campus.jpg',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF4FAF6), Color(0xFFDDF0E4)],
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFF4FAF6).withValues(alpha: 0.36),
                const Color(0xFFE3F2E8).withValues(alpha: 0.56),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lowStockCount = _menu.where((m) => m.stock <= 5).length;
    final activeOrdersCount = _orders
        .where((o) => o.status != OrderStatus.cancelled && o.status != OrderStatus.ready)
        .length;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: _sageBar,
        foregroundColor: _forestInk,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _sageAccent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.eco_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campus Bites',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _forestInk),
                ),
                Text(
                  'Fresh Canteen & Staff Radar',
                  style: TextStyle(fontSize: 12, color: _mutedInk),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: _forestInk,
              backgroundColor: Colors.white.withValues(alpha: 0.85),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            onPressed: () {
              setState(() => _walletBalance += 100);
              _showMsg('Added Rs 100 to wallet');
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Rs 100'),
          ),
          const SizedBox(width: 8),
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _sageBorder),
            ),
            child: Text(
              'Wallet  Rs ${_walletBalance.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.w600, color: _forestInk),
            ),
          ),
        ],
      ),
      body: _buildCollegeBackdrop(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FCF9).withValues(alpha: 0.88),
                border: const Border(bottom: BorderSide(color: _sageBorder)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<UserRole>(
                    style: SegmentedButton.styleFrom(
                      backgroundColor: Colors.white,
                      selectedBackgroundColor: _sageSoft,
                      selectedForegroundColor: _forestInk,
                      side: const BorderSide(color: _sageBorder),
                    ),
                    segments: const [
                      ButtonSegment(value: UserRole.student, icon: Icon(Icons.school_outlined), label: Text('Student')),
                      ButtonSegment(value: UserRole.staff, icon: Icon(Icons.badge_outlined), label: Text('Staff')),
                      ButtonSegment(value: UserRole.admin, icon: Icon(Icons.tune_rounded), label: Text('Admin')),
                    ],
                    selected: {_role},
                    onSelectionChanged: (set) => setState(() => _role = set.first),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      _metricPill('Menu', '${_menu.length}'),
                      _metricPill('Low Stock', '$lowStockCount'),
                      _metricPill('Active', '$activeOrdersCount'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _role == UserRole.student
                  ? _buildStudentView()
                  : _role == UserRole.staff
                  ? _buildStaffView()
                  : _buildAdminView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricPill(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _sageSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _forestInk),
      ),
    );
  }

  Widget _buildStudentView() {
    final categories = ['All', 'Tiffin', 'Snacks', 'Meals', 'Drinks'];
    final filtered = _menu.where((item) {
      final matchesCat = _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesSearch =
          _searchQuery.isEmpty || item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 880;
        final menuColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Search masala dosa, coffee, roll...',
                hintStyle: const TextStyle(color: _mutedInk),
                prefixIcon: const Icon(Icons.search_rounded, color: _mutedInk),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.92),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: _sageBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: _sageBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: _sageAccent, width: 1.5),
                ),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories
                  .map(
                    (c) => ChoiceChip(
                  label: Text(c),
                  selected: _selectedCategory == c,
                  onSelected: (_) => setState(() => _selectedCategory = c),
                ),
              )
                  .toList(),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final item = filtered[i];
                  final qty = _cartQty[item.id] ?? 0;
                  final lowStock = item.stock <= 5;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: _forestInk,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: _sageSoft,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        item.category,
                                        style: const TextStyle(fontSize: 11, color: _forestInk),
                                      ),
                                    ),
                                    if (lowStock)
                                      const Text(
                                        'Few left',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: _sageAccent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rs ${item.price.toStringAsFixed(0)}  •  Stock: ${item.stock}',
                                  style: const TextStyle(color: _mutedInk),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (qty > 0) ...[
                                IconButton(
                                  onPressed: () => _removeFromCart(item.id),
                                  icon: const Icon(Icons.remove_circle_outline, color: _forestInk),
                                ),
                                Text('$qty', style: const TextStyle(fontWeight: FontWeight.w700, color: _forestInk)),
                              ],
                              IconButton(
                                onPressed: item.stock > 0 ? () => _addToCart(item) : null,
                                icon: const Icon(Icons.add_circle_rounded, color: _sageAccent),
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
        );

        final sideColumn = Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tray Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _forestInk)),
                        Text('$_cartCount items', style: const TextStyle(color: _mutedInk)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_cartQty.isEmpty)
                      const Text('Your tray is empty.', style: TextStyle(color: _mutedInk))
                    else
                      ..._cartQty.entries.map((e) {
                        final m = _menu.firstWhere((item) => item.id == e.key);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${m.name} x${e.value}', style: const TextStyle(color: _forestInk)),
                              Text('Rs ${(m.price * e.value).toStringAsFixed(0)}', style: const TextStyle(color: _forestInk)),
                            ],
                          ),
                        );
                      }),
                    const Divider(height: 20, color: _sageBorder),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: _forestInk)),
                        Text(
                          'Rs ${_cartTotal.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: _forestInk),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _sageAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _placeOrder,
                        child: const Text('Place Order', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Live Staff Locations', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _forestInk)),
                    const SizedBox(height: 10),
                    ..._staffList.map(
                          (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18, color: _sageAccent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${s.name} (${s.department})', style: const TextStyle(fontWeight: FontWeight.w600, color: _forestInk)),
                                  Text('${s.statusChip} • ${s.locationText}', style: const TextStyle(fontSize: 12, color: _mutedInk)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('My Orders', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _forestInk)),
                      const SizedBox(height: 8),
                      Expanded(
                        child: _orders.isEmpty
                            ? const Center(child: Text('No orders yet.', style: TextStyle(color: _mutedInk)))
                            : ListView.builder(
                          itemCount: _orders.length,
                          itemBuilder: (context, i) {
                            final o = _orders[i];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('${o.id} • Rs ${o.total.toStringAsFixed(0)}', style: const TextStyle(color: _forestInk)),
                              subtitle: Text(o.summaryLines.join(', '), style: const TextStyle(color: _mutedInk)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Chip(
                                    label: Text(
                                      o.status.name.toUpperCase(),
                                      style: TextStyle(color: _statusColor(o.status), fontSize: 11),
                                    ),
                                  ),
                                  if (o.status == OrderStatus.placed)
                                    TextButton(
                                      onPressed: () => _cancelOrder(o),
                                      child: const Text('Cancel'),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

        if (wide) {
          return Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(flex: 3, child: menuColumn),
                const SizedBox(width: 18),
                Expanded(flex: 2, child: sideColumn),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Expanded(child: menuColumn),
              const SizedBox(height: 12),
              SizedBox(height: 360, child: sideColumn),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStaffView() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Update Staff Timetable & Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _forestInk)),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedStaffId,
                  decoration: InputDecoration(
                    labelText: 'Faculty Member',
                    filled: true,
                    fillColor: const Color(0xFFF4FAF6),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: _staffList
                      .map((s) => DropdownMenuItem(value: s.id, child: Text('${s.name} (${s.department})')))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    final s = _staffList.firstWhere((e) => e.id == v);
                    setState(() {
                      _selectedStaffId = v;
                      _locationController.text = s.locationText;
                      _selectedChip = s.statusChip;
                    });
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: 'Custom Room / Lab / Block',
                    filled: true,
                    fillColor: const Color(0xFFF4FAF6),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: ['Available', 'In Class', 'On Leave']
                      .map(
                        (chip) => ChoiceChip(
                      label: Text(chip),
                      selected: _selectedChip == chip,
                      onSelected: (_) => setState(() => _selectedChip = chip),
                    ),
                  )
                      .toList(),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _sageAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _saveStaffLocation,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Status'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdminView() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Add Menu Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _forestInk)),
                const SizedBox(height: 12),
                TextField(
                  controller: _adminNameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Item Name',
                    filled: true,
                    fillColor: const Color(0xFFF4FAF6),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 190,
                      child: DropdownButtonFormField<String>(
                        value: _adminCategory,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          filled: true,
                          fillColor: const Color(0xFFF4FAF6),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        items: ['Tiffin', 'Snacks', 'Meals', 'Drinks']
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _adminCategory = v ?? 'Snacks'),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: TextField(
                        controller: _adminPriceCtrl,
                        decoration: InputDecoration(
                          labelText: 'Price (Rs)',
                          filled: true,
                          fillColor: const Color(0xFFF4FAF6),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: TextField(
                        controller: _adminStockCtrl,
                        decoration: InputDecoration(
                          labelText: 'Stock',
                          filled: true,
                          fillColor: const Color(0xFFF4FAF6),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _sageAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _addNewMenuItem,
                  child: const Text('Add to Menu'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kitchen Orders Queue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _forestInk)),
                const SizedBox(height: 8),
                if (_orders.isEmpty)
                  const Text('Orders placed by students will show up here.', style: TextStyle(color: _mutedInk))
                else
                  ..._orders.map(
                        (o) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${o.id} • ${o.summaryLines.join(', ')}', style: const TextStyle(color: _forestInk)),
                      subtitle: Text('Status: ${o.status.name.toUpperCase()}', style: const TextStyle(color: _mutedInk)),
                      trailing: (o.status == OrderStatus.placed || o.status == OrderStatus.preparing)
                          ? FilledButton.tonal(
                        onPressed: () => _advanceOrderStatus(o),
                        child: Text(o.status == OrderStatus.placed ? 'Start Prep' : 'Mark Ready'),
                      )
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}