import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'order_page.dart';
import 'report_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('orders');
    if (data != null) {
      setState(() {
        orders = List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  void onOrdersChanged(List<Map<String, dynamic>> updatedOrders) {
    setState(() {
      orders = updatedOrders;
    });
  }

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // hapus data login jika ada
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  final List<Map<String, String>> services = [
    {'name': 'Cuci + Setrika', 'price': 'Rp5.000 / kg', 'image': 'assets/images/cuci_setrika.jpeg'},
    {'name': 'Cuci Kering', 'price': 'Rp4.000 / kg', 'image': 'assets/images/cuci_kering.jpeg'},
    {'name': 'Setrika Saja', 'price': 'Rp3.000 / kg', 'image': 'assets/images/setrika.jpeg'},
    {'name': 'Sprei', 'price': 'Rp7.000', 'image': 'assets/images/sprei.jpeg'},
    {'name': 'Selimut Kecil', 'price': 'Rp8.000', 'image': 'assets/images/selimut_kecil.jpeg'},
    {'name': 'Selimut Besar', 'price': 'Rp10.000', 'image': 'assets/images/selimut_besar.jpeg'},
    {'name': 'Bedcover Kecil', 'price': 'Rp10.000', 'image': 'assets/images/bedcover_kecil.jpeg'},
    {'name': 'Bedcover Besar', 'price': 'Rp20.000', 'image': 'assets/images/bedcover_besar.jpeg'},
    {'name': 'Boneka', 'price': 'Rp35.000', 'image': 'assets/images/boneka.jpeg'},
  ];

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: services.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.8,
          ),
          itemBuilder: (context, index) {
            final item = services[index];
            return Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.asset(item['image']!, fit: BoxFit.cover),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Text(item['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1565C0)), textAlign: TextAlign.center),
                        const SizedBox(height: 4),
                        Text(item['price']!, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      OrderPage(orders: orders, onOrdersChanged: onOrdersChanged),
      ReportPage(orders: orders, onOrdersChanged: onOrdersChanged),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? 'Katalog Laundry'
              : _selectedIndex == 1
                  ? 'Kelola Pesanan'
                  : 'Laporan Transaksi',
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: _selectedIndex == 0
            ? [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: logout,
                )
              ]
            : null,
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF1565C0),
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color(0xFFFFF8E1),
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_basket), label: 'Pesanan'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Laporan'),
        ],
      ),
    );
  }
}
