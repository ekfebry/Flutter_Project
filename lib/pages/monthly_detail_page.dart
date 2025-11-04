import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MonthlyDetailPage extends StatefulWidget {
  final List<Map<String, dynamic>> orders;

  const MonthlyDetailPage({
    super.key,
    required this.orders,
  });

  @override
  State<MonthlyDetailPage> createState() => _MonthlyDetailPageState();
}

class _MonthlyDetailPageState extends State<MonthlyDetailPage> {
  DateTime selectedMonth = DateTime.now();
  late List<Map<String, dynamic>> filteredOrders;

  final DateFormat monthFormat = DateFormat('MMMM yyyy');
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    filterOrders();
  }

  void filterOrders() {
    filteredOrders = widget.orders.where((o) {
      final orderDate = DateTime.parse(o['dateIn']);
      return orderDate.year == selectedMonth.year &&
          orderDate.month == selectedMonth.month;
    }).toList();
    setState(() {});
  }

  Future<void> pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedMonth,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedMonth = DateTime(picked.year, picked.month);
      });
      filterOrders();
    }
  }

  int get totalRevenue => filteredOrders.fold<int>(
        0,
        (sum, o) => sum + ((o['total'] ?? 0) as num).toInt(),
      );

  int get totalCustomers => filteredOrders.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: const Text('Detail Bulanan', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1565C0),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Bulan: ${monthFormat.format(selectedMonth)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('Jumlah Pelanggan: $totalCustomers', style: const TextStyle(fontSize: 16)),
                Text('Pendapatan: Rp $totalRevenue', style: const TextStyle(fontSize: 16)),
              ],
            ),
            const Divider(height: 20),
            Expanded(
              child: filteredOrders.isEmpty
                  ? const Center(child: Text('Tidak ada transaksi'))
                  : ListView.builder(
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];
                        return Card(
                          child: ListTile(
                            title: Text(order['name']),
                            subtitle: Text(
                              'Tanggal Masuk: ${dateFormat.format(DateTime.parse(order['dateIn']))}',
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1565C0),
        child: const Icon(Icons.calendar_today, color: Colors.white),
        onPressed: pickMonth,
      ),
    );
  }
}
