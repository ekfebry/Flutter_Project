import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';
import '../models/order.dart';

class StorageService {
  static const _keyCustomers = 'customers';
  static const _keyOrders = 'orders';

  Future<List<Customer>> getCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyCustomers);
    if (data == null) return [];
    return (jsonDecode(data) as List)
        .map((e) => Customer.fromJson(e))
        .toList();
  }

  Future<void> saveCustomers(List<Customer> customers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCustomers, jsonEncode(customers));
  }

  Future<List<Order>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyOrders);
    if (data == null) return [];
    return (jsonDecode(data) as List)
        .map((e) => Order.fromJson(e))
        .toList();
  }

  Future<void> saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyOrders, jsonEncode(orders));
  }
}
