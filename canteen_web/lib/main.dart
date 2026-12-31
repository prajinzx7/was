import 'package:flutter/material.dart';
import 'api_service.dart';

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
  String name;
  String department;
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
  final String orderedBy;
  final String roleLabel;
  final List<String> summaryLines;
  final double total;
  OrderStatus status;

  OrderRecord({
    required this.id,
    required this.orderedBy,
    required this.roleLabel,
    required this.summaryLines,
    required this.total,
    required this.status,
  });
}

class CampusBitesApp extends StatelessWidget {
  const CampusBitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const sagePrimary = Color(0xFF2E6F4E);
    const sageSoft = Color(0xFFE5F4EB);
    const sageBg = Color(0xFFF4FAF6);
    const sageBorder = Color(0xFFBDDAC5);
    const forestInk = Color(0xFF142D1F);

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
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w800, color: forestInk, letterSpacing: -0.4),
          titleMedium: TextStyle(fontWeight: FontWeight.w800, color: forestInk),
          bodyMedium: TextStyle(fontWeight: FontWeight.w500, color: forestInk),
        ),
        cardTheme: CardThemeData(
          elevation: 6,
          shadowColor: const Color(0xFF1F4E36).withValues(alpha: 0.14),
          color: Colors.white.withValues(alpha: 0.84),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: sageBorder, width: 1.3),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: sageSoft,
          selectedColor: const Color(0xFFBCE3CA),
          side: const BorderSide(color: sageBorder),
          labelStyle: const TextStyle(color: forestInk, fontWeight: FontWeight.w700),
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
  static const Color _sageAccent = Color(0xFF2E6F4E);
  static const Color _sageSoft = Color(0xFFDDF0E4);
  static const Color _sageBorder = Color(0xFFBDDAC5);
  static const Color _forestInk = Color(0xFF142D1F);
  static const Color _mutedInk = Color(0xFF4B6B5A);

  UserRole _role = UserRole.student;
  double _accountBalance = 250.0;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isPlacingOrder = false;

  final Map<String, int> _cartQty = {};

  final TextEditingController _studentNameCtrl =
  TextEditingController(text: 'Guest Student');
  final TextEditingController _rollNoCtrl = TextEditingController();

  final TextEditingController _staffNameCtrl = TextEditingController();
  final TextEditingController _staffDeptCtrl = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String _selectedChip = 'Available';

  final TextEditingController _adminNameCtrl = TextEditingController();
  final TextEditingController _adminPriceCtrl = TextEditingController(text: '15');
  final TextEditingController _adminStockCtrl = TextEditingController(text: '20');
  String _adminCategory = 'Items';

  final List<MenuItem> _menu = [
    // Items
    MenuItem(id: 'm1', name: 'Tea', category: 'Items', price: 12, stock: 40),
    MenuItem(id: 'm2', name: 'Coffee', category: 'Items', price: 15, stock: 35),
    MenuItem(id: 'm3', name: 'Unibic Chocolate Cookie', category: 'Items', price: 10, stock: 4),
    MenuItem(id: 'm4', name: 'Vada', category: 'Items', price: 10, stock: 30),

    // A2B Packet
    MenuItem(id: 'm5', name: 'Mini Thattai', category: 'A2B Packet', price: 10, stock: 20),
    MenuItem(id: 'm6', name: 'Ompodi', category: 'A2B Packet', price: 10, stock: 3),
    MenuItem(id: 'm7', name: 'Moong Dal', category: 'A2B Packet', price: 10, stock: 20),
    MenuItem(id: 'm8', name: 'Alu Bhujia', category: 'A2B Packet', price: 10, stock: 20),
    MenuItem(id: 'm9', name: 'Murukku', category: 'A2B Packet', price: 10, stock: 20),
    MenuItem(id: 'm10', name: 'Mixture', category: 'A2B Packet', price: 10, stock: 20),

    // Ice Cream
    MenuItem(id: 'm11', name: 'Mini Cone', category: 'Ice Cream', price: 20, stock: 15),
    MenuItem(id: 'm12', name: 'Cup Ice Cream', category: 'Ice Cream', price: 25, stock: 15),
    MenuItem(id: 'm13', name: 'Mini Kulfi', category: 'Ice Cream', price: 15, stock: 5),
    MenuItem(id: 'm14', name: 'Pista Large Kulfi', category: 'Ice Cream', price: 30, stock: 10),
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
    _studentNameCtrl.dispose();
    _rollNoCtrl.dispose();
    _staffNameCtrl.dispose();
    _staffDeptCtrl.dispose();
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
        content: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: _forestInk,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Items':
        return Icons.local_cafe_rounded;
      case 'A2B Packet':
        return Icons.inventory_2_rounded;
      case 'Ice Cream':
        return Icons.icecream_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  IconData _statusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return Icons.schedule_rounded;
      case OrderStatus.preparing:
        return Icons.soup_kitchen_rounded;
      case OrderStatus.ready:
        return Icons.check_circle_rounded;
      case OrderStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }

  Widget _itemRefImage(MenuItem item) {
    IconData icon;
    Color bg;
    Color fg;
    final lower = item.name.toLowerCase();

    if (item.category == 'Ice Cream') {
      icon = lower.contains('cup') ? Icons.icecream_outlined : Icons.icecream_rounded;
      bg = const Color(0xFFFFF3E0);
      fg = const Color(0xFFE65100);
    } else if (item.category == 'A2B Packet') {
      icon = Icons.inventory_2_rounded;
      bg = const Color(0xFFE8F5E9);
      fg = const Color(0xFF2E7D32);
    } else if (lower.contains('tea') || lower.contains('coffee')) {
      icon = lower.contains('tea') ? Icons.emoji_food_beverage_rounded : Icons.coffee_rounded;
      bg = const Color(0xFFEFEBE9);
      fg = const Color(0xFF4E342E);
    } else if (lower.contains('cookie')) {
      icon = Icons.cookie_rounded;
      bg = const Color(0xFFFFF8E1);
      fg = const Color(0xFF8D6E63);
    } else {
      icon = Icons.lunch_dining_rounded;
      bg = const Color(0xFFE0F2F1);
      fg = const Color(0xFF00695C);
    }

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.3), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: fg.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: fg, size: 28),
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

  Future<void> _placeOrder({required String orderedBy, required String roleLabel}) async {
    if (_isPlacingOrder) return;
    if (_cartQty.isEmpty) {
      _showMsg('Pick an item first');
      return;
    }

    final total = _cartTotal;
    if (roleLabel == 'Student' && _accountBalance < total) {
      _showMsg('Low account balance to place this order');
      return;
    }

    final String typedName = _studentNameCtrl.text.trim();
    final String rollNo = _rollNoCtrl.text.trim();
    final String finalCustomer = roleLabel == 'Student'
        ? (typedName.isEmpty ? 'Guest Student' : typedName)
        : orderedBy;
    final String displayCustomer =
    (roleLabel == 'Student' && rollNo.isNotEmpty) ? '$finalCustomer ($rollNo)' : finalCustomer;

    final itemsPayload = [];
    final lines = <String>[];
    for (final entry in _cartQty.entries) {
      final item = _menu.firstWhere((m) => m.id == entry.key);
      itemsPayload.add({
        'id': item.id,
        'name': item.name,
        'qty': entry.value,
        'price': item.price,
      });
      lines.add('${item.name} x${entry.value}');
    }

    setState(() => _isPlacingOrder = true);
    bool apiSucceeded = false;

    try {
      await ApiService.createOrder(
        orderedBy: finalCustomer,
        rollNo: roleLabel == 'Student' && rollNo.isNotEmpty ? rollNo : null,
        role: roleLabel,
        items: itemsPayload,
        total: total,
      );
      apiSucceeded = true;
    } catch (_) {
      apiSucceeded = false;
    }

    setState(() {
      for (final entry in _cartQty.entries) {
        final item = _menu.firstWhere((m) => m.id == entry.key);
        item.stock = (item.stock - entry.value).clamp(0, 999);
      }
      if (roleLabel == 'Student') {
        _accountBalance -= total;
      }
      _orders.insert(
        0,
        OrderRecord(
          id: 'CB-${101 + _orders.length}',
          orderedBy: displayCustomer,
          roleLabel: roleLabel,
          summaryLines: lines,
          total: total,
          status: OrderStatus.placed,
        ),
      );
      _cartQty.clear();
      _isPlacingOrder = false;
    });

    if (apiSucceeded) {
      _showMsg('Order placed by $displayCustomer (synced with API)!');
    } else {
      _showMsg('Order placed by $displayCustomer (local fallback — check API).');
    }
  }

  void _cancelOrder(OrderRecord order) {
    if (order.status == OrderStatus.cancelled || order.status == OrderStatus.ready) {
      return;
    }
    setState(() {
      order.status = OrderStatus.cancelled;
      if (order.roleLabel == 'Student') {
        _accountBalance += order.total;
      }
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
    _showMsg('${order.id} cancelled — stock restored.');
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
    final name = _staffNameCtrl.text.trim();
    final dept = _staffDeptCtrl.text.trim();
    final loc = _locationController.text.trim();
    if (name.isEmpty || dept.isEmpty || loc.isEmpty) {
      _showMsg('Please type Staff Name, Department, and Location');
      return;
    }
    setState(() {
      final existingIndex = _staffList.indexWhere(
            (s) => s.name.toLowerCase() == name.toLowerCase(),
      );
      if (existingIndex >= 0) {
        _staffList[existingIndex].department = dept;
        _staffList[existingIndex].locationText = loc;
        _staffList[existingIndex].statusChip = _selectedChip;
      } else {
        _staffList.insert(
          0,
          StaffProfile(
            id: 's${_staffList.length + 1}',
            name: name,
            department: dept,
            locationText: loc,
            statusChip: _selectedChip,
          ),
        );
      }
    });
    _showMsg('$name status saved for students.');
  }

  void _adjustStock(MenuItem item, int delta) {
    setState(() {
      item.stock = (item.stock + delta).clamp(0, 999);
    });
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
    _showMsg('$name added to $_adminCategory.');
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

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: _sageAccent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 17),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _forestInk),
        ),
      ],
    );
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
                const Color(0xFFF4FAF6).withValues(alpha: 0.16),
                const Color(0xFFE3F2E8).withValues(alpha: 0.36),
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
        toolbarHeight: 74,
        backgroundColor: _sageBar.withValues(alpha: 0.96),
        foregroundColor: _forestInk,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E6F4E), Color(0xFF4F9D75)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _sageAccent.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.eco_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campus Bites',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _forestInk, letterSpacing: -0.4),
                ),
                Text(
                  'Smart Canteen & Staff Radar',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _mutedInk),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_role == UserRole.student)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _sageBorder, width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: _forestInk.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.account_balance_wallet_rounded, size: 17, color: _sageAccent),
                  const SizedBox(width: 7),
                  Text(
                    'Account Balance  Rs ${_accountBalance.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: _forestInk),
                  ),
                ],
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
                color: const Color(0xFFF8FCF9).withValues(alpha: 0.90),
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
                      ButtonSegment(value: UserRole.student, icon: Icon(Icons.school_outlined), label: Text('Student', style: TextStyle(fontWeight: FontWeight.w700))),
                      ButtonSegment(value: UserRole.staff, icon: Icon(Icons.badge_outlined), label: Text('Staff', style: TextStyle(fontWeight: FontWeight.w700))),
                      ButtonSegment(value: UserRole.admin, icon: Icon(Icons.tune_rounded), label: Text('Admin', style: TextStyle(fontWeight: FontWeight.w700))),
                    ],
                    selected: {_role},
                    onSelectionChanged: (set) => setState(() => _role = set.first),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      _metricPill('Menu', '${_menu.length}'),
                      _metricPill('Low Stock', '$lowStockCount'),
                      _metricPill('Orders', '${_orders.length}'),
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
        border: Border.all(color: _sageBorder),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _forestInk),
      ),
    );
  }

  Widget _buildMenuBrowser({required String orderedBy, required String roleLabel}) {
    final categories = ['All', 'Items', 'A2B Packet', 'Ice Cream'];
    final filtered = _menu.where((item) {
      final matchesCat = _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesSearch =
          _searchQuery.isEmpty || item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: 'Search tea, vada, murukku, kulfi...',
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
              borderSide: const BorderSide(color: _sageAccent, width: 1.6),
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
              avatar: Icon(_categoryIcon(c), size: 17, color: _forestInk),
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
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      _itemRefImage(item),
                      const SizedBox(width: 14),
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
                                    fontWeight: FontWeight.w800,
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
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _forestInk),
                                  ),
                                ),
                                if (lowStock)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEBEE),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      'Low stock',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFFC62828),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: _sageAccent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Rs ${item.price.toStringAsFixed(0)}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Stock: ${item.stock}',
                                  style: const TextStyle(color: _mutedInk, fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                              ],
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
                            Text('$qty', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _forestInk)),
                          ],
                          IconButton(
                            onPressed: item.stock > 0 ? () => _addToCart(item) : null,
                            icon: const Icon(Icons.add_circle_rounded, color: _sageAccent, size: 28),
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
  }

  Widget _buildTrayCard({required String orderedBy, required String roleLabel}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionHeader('Tray ($roleLabel)', Icons.shopping_bag_rounded),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _sageSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('$_cartCount items', style: const TextStyle(color: _forestInk, fontWeight: FontWeight.w800, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_cartQty.isEmpty)
              const Text('Your tray is empty.', style: TextStyle(color: _mutedInk))
            else
              ..._cartQty.entries.map((e) {
                final m = _menu.firstWhere((item) => item.id == e.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${m.name} x${e.value}', style: const TextStyle(color: _forestInk, fontWeight: FontWeight.w600)),
                      Text('Rs ${(m.price * e.value).toStringAsFixed(0)}', style: const TextStyle(color: _forestInk, fontWeight: FontWeight.w800)),
                    ],
                  ),
                );
              }),
            const Divider(height: 20, color: _sageBorder),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: _forestInk)),
                Text(
                  'Rs ${_cartTotal.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: _sageAccent),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (roleLabel == 'Student') ...[
              TextField(
                controller: _studentNameCtrl,
                decoration: InputDecoration(
                  labelText: 'Student Name',
                  hintText: 'Enter student name',
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFF4FAF6),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _rollNoCtrl,
                decoration: InputDecoration(
                  labelText: 'Roll No. (optional)',
                  hintText: 'e.g. 23CS045',
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFF4FAF6),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _sageAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _isPlacingOrder
                    ? null
                    : () => _placeOrder(orderedBy: orderedBy, roleLabel: roleLabel),
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  _isPlacingOrder ? 'Placing Order...' : 'Place Order',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 880;
        final menuColumn = _buildMenuBrowser(orderedBy: 'Student', roleLabel: 'Student');

        final sideColumn = SingleChildScrollView(
          child: Column(
            children: [
              _buildTrayCard(orderedBy: 'Student', roleLabel: 'Student'),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionHeader('Live Staff Locations', Icons.location_on_rounded),
                      const SizedBox(height: 12),
                      ..._staffList.map(
                            (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 17,
                                backgroundColor: _sageSoft,
                                child: const Icon(Icons.person_pin_circle_rounded, size: 19, color: _sageAccent),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${s.name} (${s.department})', style: const TextStyle(fontWeight: FontWeight.w800, color: _forestInk)),
                                    Text('${s.statusChip} • ${s.locationText}', style: const TextStyle(fontSize: 12, color: _mutedInk, fontWeight: FontWeight.w600)),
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
              SizedBox(
                height: 240,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeader('My Orders', Icons.receipt_long_rounded),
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
                                title: Text('${o.id} • Rs ${o.total.toStringAsFixed(0)}', style: const TextStyle(color: _forestInk, fontWeight: FontWeight.w800)),
                                subtitle: Text('${o.orderedBy} (${o.roleLabel})\n${o.summaryLines.join(', ')}', style: const TextStyle(color: _mutedInk, fontWeight: FontWeight.w600)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Chip(
                                      avatar: Icon(_statusIcon(o.status), size: 15, color: _statusColor(o.status)),
                                      label: Text(
                                        o.status.name.toUpperCase(),
                                        style: TextStyle(color: _statusColor(o.status), fontSize: 11, fontWeight: FontWeight.w800),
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
          ),
        );

        if (wide) {
          return Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
    final staffDisplayName = _staffNameCtrl.text.trim().isEmpty ? 'Staff Member' : _staffNameCtrl.text.trim();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 880;

        final locationCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Staff Location & Status', Icons.badge_rounded),
                const SizedBox(height: 4),
                const Text('Type your details below to update live board', style: TextStyle(fontSize: 12, color: _mutedInk, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                TextField(
                  controller: _staffNameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Staff Name (e.g., Prof. Karthik)',
                    prefixIcon: const Icon(Icons.person_outline, color: _mutedInk),
                    filled: true,
                    fillColor: const Color(0xFFF4FAF6),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _staffDeptCtrl,
                  decoration: InputDecoration(
                    labelText: 'Department (e.g., CSE / ECE)',
                    prefixIcon: const Icon(Icons.apartment_rounded, color: _mutedInk),
                    filled: true,
                    fillColor: const Color(0xFFF4FAF6),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: 'Custom Room / Lab / Block',
                    prefixIcon: const Icon(Icons.location_on_outlined, color: _mutedInk),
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
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _sageAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _saveStaffLocation,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Staff Status', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        );

        final staffOrderArea = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _sectionHeader('Quick Staff Canteen Order', Icons.restaurant_menu_rounded),
            ),
            Expanded(child: _buildMenuBrowser(orderedBy: staffDisplayName, roleLabel: 'Staff')),
            const SizedBox(height: 12),
            _buildTrayCard(orderedBy: staffDisplayName, roleLabel: 'Staff'),
          ],
        );

        if (wide) {
          return Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: SingleChildScrollView(child: locationCard)),
                const SizedBox(width: 18),
                Expanded(flex: 3, child: staffOrderArea),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              locationCard,
              const SizedBox(height: 12),
              Expanded(child: staffOrderArea),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdminView() {
    final lowStockItems = _menu.where((m) => m.stock <= 5).toList();
    final totalRevenue = _orders
        .where((o) => o.status != OrderStatus.cancelled)
        .fold<double>(0, (sum, o) => sum + o.total);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        if (lowStockItems.isNotEmpty)
          Card(
            color: const Color(0xFFFFEBEE).withValues(alpha: 0.94),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: Color(0xFFEF9A9A), width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_rounded, color: Color(0xFFC62828), size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Low Stock Alert!',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFFB71C1C)),
                        ),
                        Text(
                          'Running out soon: ${lowStockItems.map((m) => '${m.name} (${m.stock} left)').join(', ')}',
                          style: const TextStyle(color: Color(0xFF7F1D1D), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (lowStockItems.isNotEmpty) const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _adminKpiCard('Total Orders', '${_orders.length}', Icons.receipt_long_rounded),
            _adminKpiCard('Low Stock Items', '${lowStockItems.length}', Icons.warning_amber_rounded),
            _adminKpiCard('Total Revenue', 'Rs ${totalRevenue.toStringAsFixed(0)}', Icons.currency_rupee_rounded),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Add Menu Item', Icons.add_circle_outline_rounded),
                const SizedBox(height: 14),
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
                        initialValue: _adminCategory,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          filled: true,
                          fillColor: const Color(0xFFF4FAF6),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        items: ['Items', 'A2B Packet', 'Ice Cream']
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _adminCategory = v ?? 'Items'),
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
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _sageAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _addNewMenuItem,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add to Menu', style: TextStyle(fontWeight: FontWeight.w800)),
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
                _sectionHeader('Live Stock Inventory', Icons.inventory_rounded),
                const SizedBox(height: 12),
                ..._menu.map(
                      (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        _itemRefImage(item),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800, color: _forestInk)),
                              Text(
                                '${item.category} • Rs ${item.price.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 12, color: _mutedInk, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: item.stock <= 5 ? const Color(0xFFFFEBEE) : _sageSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Stock: ${item.stock}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: item.stock <= 5 ? const Color(0xFFC62828) : _forestInk,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove 1',
                          onPressed: () => _adjustStock(item, -1),
                          icon: const Icon(Icons.remove_circle_outline, color: _forestInk),
                        ),
                        IconButton(
                          tooltip: 'Add 5',
                          onPressed: () => _adjustStock(item, 5),
                          icon: const Icon(Icons.add_box_rounded, color: _sageAccent),
                        ),
                      ],
                    ),
                  ),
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
                _sectionHeader('Orders Queue & Customer Details', Icons.list_alt_rounded),
                const SizedBox(height: 10),
                if (_orders.isEmpty)
                  const Text('Orders placed by students and staff will show up here.', style: TextStyle(color: _mutedInk))
                else
                  ..._orders.map(
                        (o) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: _statusColor(o.status).withValues(alpha: 0.14),
                        child: Icon(_statusIcon(o.status), color: _statusColor(o.status)),
                      ),
                      title: Text(
                        '${o.id} • ${o.orderedBy} (${o.roleLabel}) — Rs ${o.total.toStringAsFixed(0)}',
                        style: const TextStyle(color: _forestInk, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${o.summaryLines.join(', ')}\nStatus: ${o.status.name.toUpperCase()}',
                        style: const TextStyle(color: _mutedInk, fontWeight: FontWeight.w600),
                      ),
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

  Widget _adminKpiCard(String title, String value, IconData icon) {
    return SizedBox(
      width: 215,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _sageSoft,
                child: Icon(icon, color: _sageAccent),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _forestInk)),
                  Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _mutedInk)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}