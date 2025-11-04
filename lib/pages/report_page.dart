import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'order_page.dart';
import 'monthly_detail_page.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

class ReportPage extends StatefulWidget {
  final List<Map<String, dynamic>> orders;
  final Function(List<Map<String, dynamic>>) onOrdersChanged;

  const ReportPage({
    super.key,
    required this.orders,
    required this.onOrdersChanged,
  });

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

  void editOrder(Map<String, dynamic> order) async {
    final updatedOrder = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => OrderPage(
          orders: widget.orders,
          onOrdersChanged: widget.onOrdersChanged,
          editOrder: order,
        ),
      ),
    );

    if (updatedOrder != null) {
      final ordersList = List<Map<String, dynamic>>.from(widget.orders);
      final index = ordersList.indexWhere((o) => o['id'] == updatedOrder['id']);
      if (index != -1) {
        ordersList[index] = updatedOrder;
      } else {
        ordersList.add(updatedOrder);
      }
      widget.onOrdersChanged(ordersList);
      setState(() {});
    }
  }

  void deleteOrder(String id) {
    final ordersList = List<Map<String, dynamic>>.from(widget.orders)
      ..removeWhere((o) => o['id'] == id);
    widget.onOrdersChanged(ordersList);
    setState(() {});
  }

  Future<void> printReceipt(Map<String, dynamic> order) async {
    final pdf = pw.Document();
    final thermalPage = PdfPageFormat(80 * PdfPageFormat.mm, double.infinity, marginAll: 5);
    final logo = await imageFromAssetBundle('assets/icons/arfala_icon.png');

    pdf.addPage(
      pw.Page(
        pageFormat: thermalPage,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(child: pw.Image(logo, width: 60, height: 60)),
            pw.SizedBox(height: 5),
            pw.Center(
              child: pw.Text(
                'Laundry Arfala',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Divider(),
            pw.Text('Nama: ${order['name']}'),
            pw.Text('No HP: ${order['phone']}'),
            pw.Text('Layanan: ${order['service']}'),
            if (order['weight'] != null && order['weight'] > 0)
              pw.Text(
                'Jumlah: ${order['weight']} '
                '${['Sprei','Selimut','Bedcover','Boneka'].contains(order['service']) ? 'pcs' : 'kg'}',
              ),
            pw.Text('Tanggal Masuk: ${dateFormat.format(DateTime.parse(order['dateIn']))}'),
            pw.Text('Tanggal Diambil: ${dateFormat.format(DateTime.parse(order['dateOut']))}'),
            pw.Divider(),
            pw.Text('Total: Rp ${order['total']}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Center(child: pw.Text('Terima Kasih', style: pw.TextStyle(fontSize: 12))),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1), // krem

      body: widget.orders.isEmpty
          ? const Center(child: Text('Belum ada transaksi'))
          : ListView.builder(
              itemCount: widget.orders.length,
              itemBuilder: (context, index) {
                final order = widget.orders[index];
                return Card(
                  child: ListTile(
                    title: Text('${order['name']} - ${order['service']}'),
                    subtitle: Text(
                      'HP: ${order['phone']}\n'
                      'Masuk: ${dateFormat.format(DateTime.parse(order['dateIn']))} | '
                      'Ambil: ${dateFormat.format(DateTime.parse(order['dateOut']))}\n'
                      'Jumlah: ${order['weight']} ${['Sprei','Selimut','Bedcover','Boneka'].contains(order['service']) ? 'pcs' : 'kg'}\n'
                      'Total: Rp ${order['total']}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => editOrder(order),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteOrder(order['id']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.print, color: Colors.blue),
                          onPressed: () => printReceipt(order),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1565C0),
        child: const Icon(Icons.calendar_today, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MonthlyDetailPage(
                orders: widget.orders,
              ),
            ),
          );
        },
      ),
    );
  }
}
