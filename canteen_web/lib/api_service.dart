import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<List> fetchMenu() async {
    final res = await http.get(Uri.parse('$baseUrl/menu'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load menu: ${res.statusCode}');
    }
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return decoded;
    }
    if (decoded is Map && decoded['items'] is List) {
      return decoded['items'];
    }
    return [];
  }

  static Future<List> fetchOrders() async {
    final res = await http.get(Uri.parse('$baseUrl/orders'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load orders: ${res.statusCode}');
    }
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return decoded;
    }
    if (decoded is Map && decoded['orders'] is List) {
      return decoded['orders'];
    }
    return [];
  }

  static Future createOrder({
    required String orderedBy,
    String? rollNo,
    required String role,
    required List items,
    required double total,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'ordered_by': orderedBy,
        'roll_no': rollNo,
        'role': role,
        'items': items,
        'total': total,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Order failed: ${res.body}');
    }
    final decoded = jsonDecode(res.body);
    return decoded is Map ? decoded : {};
  }

  static Future updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/orders/$orderId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (res.statusCode != 200) {
      throw Exception('Status update failed: ${res.body}');
    }
    final decoded = jsonDecode(res.body);
    return decoded is Map ? decoded : {};
  }
}