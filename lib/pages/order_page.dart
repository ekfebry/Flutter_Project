import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderPage extends StatefulWidget {
  final List<Map<String, dynamic>> orders;
  final Function(List<Map<String, dynamic>>) onOrdersChanged;
  final Map<String, dynamic>? editOrder;

  const OrderPage({
    super.key,
    required this.orders,
    required this.onOrdersChanged,
    this.editOrder,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _formKey = GlobalKey<FormState>();
  final uuid = const Uuid();

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController weightController;
  DateTime? dateIn;
  DateTime? dateOut;
  String selectedService = 'Cuci + Setrika';
  String? sizeType;

  final List<String> services = [
    'Cuci + Setrika',
    'Cuci Kering',
    'Setrika Saja',
    'Sprei',
    'Selimut',
    'Bedcover',
    'Boneka'
  ];

  final Map<String, int> pricePerKg = {
    'Cuci + Setrika': 5000,
    'Cuci Kering': 4000,
    'Setrika Saja': 3000,
  };

  final Map<String, Map<String, int>> pricePerItem = {
    'Sprei': {'Kecil': 7000, 'Besar': 10000},
    'Selimut': {'Kecil': 8000, 'Besar': 15000},
    'Bedcover': {'Kecil': 20000, 'Besar': 30000},
    'Boneka': {'Kecil': 20000, 'Besar': 35000},
  };

  bool get isPerItemService =>
      ['Sprei', 'Selimut', 'Bedcover', 'Boneka'].contains(selectedService);

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    weightController = TextEditingController();

    if (widget.editOrder != null) {
      final order = widget.editOrder!;
      nameController.text = order['name'];
      phoneController.text = order['phone'];
      selectedService = order['service'];
      weightController.text = order['weight'].toString();
      dateIn = DateTime.parse(order['dateIn']);
      dateOut = DateTime.parse(order['dateOut']);
      sizeType = order['size'];
    }
  }

  Future<void> saveOrders(List<Map<String, dynamic>> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonFriendlyOrders = orders.map((o) {
      return {
        'id': o['id'],
        'name': o['name'],
        'phone': o['phone'],
        'service': o['service'],
        'weight': o['weight'],
        'size': o['size'],
        'total': o['total'],
        'dateIn': o['dateIn'].toString(),
        'dateOut': o['dateOut'].toString(),
      };
    }).toList();
    await prefs.setString('orders', jsonEncode(jsonFriendlyOrders));
  }

  Future<void> pickDateIn() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dateIn ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => dateIn = picked);
  }

  Future<void> pickDateOut() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dateOut ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => dateOut = picked);
  }

  Future<void> _chooseSizeDialog() async {
    String? selected = await showDialog<String>(
      context: context,
      builder: (context) => Material(
        type: MaterialType.transparency,
        child: AlertDialog(
          title: Text('Pilih Ukuran $selectedService'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                  title: const Text('Kecil'),
                  onTap: () => Navigator.pop(context, 'Kecil')),
              ListTile(
                  title: const Text('Besar'),
                  onTap: () => Navigator.pop(context, 'Besar')),
            ],
          ),
        ),
      ),
    );
    if (selected != null) setState(() => sizeType = selected);
  }

  Future<void> addOrUpdateOrder() async {
    if (!_formKey.currentState!.validate() || dateIn == null || dateOut == null) return;

    double quantity = double.tryParse(weightController.text) ?? 0;
    int total = 0;

    if (isPerItemService) {
      if (sizeType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pilih ukuran terlebih dahulu')));
        return;
      }
      total = (pricePerItem[selectedService]![sizeType!]! * quantity).toInt();
    } else {
      int rounded = (quantity % 1 <= 0.5) ? quantity.floor() : quantity.ceil();
      total = pricePerKg[selectedService]! * rounded;
    }

    final newOrder = {
      'id': widget.editOrder?['id'] ?? uuid.v4(),
      'name': nameController.text,
      'phone': phoneController.text,
      'service': selectedService,
      'weight': quantity,
      'size': sizeType,
      'total': total,
      'dateIn': dateIn!.toIso8601String(),
      'dateOut': dateOut!.toIso8601String(),
    };

    final ordersList = List<Map<String, dynamic>>.from(widget.orders);
    final index = ordersList.indexWhere((o) => o['id'] == newOrder['id']);
    if (index != -1) {
      ordersList[index] = newOrder;
    } else {
      ordersList.add(newOrder);
    }

    widget.onOrdersChanged(ordersList);
    await saveOrders(ordersList);

    if (!mounted) return;
    Navigator.pop(context, newOrder);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pelanggan',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Masukkan nama pelanggan' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Nomor Telepon',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? 'Masukkan nomor telepon' : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: selectedService,
                items: services
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (value) async {
                  setState(() {
                    selectedService = value!;
                    sizeType = null;
                  });
                  if (isPerItemService) await _chooseSizeDialog();
                },
                decoration: const InputDecoration(
                  labelText: 'Jenis Layanan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isPerItemService ? 'Jumlah (pcs)' : 'Berat (kg)',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Masukkan ${isPerItemService ? 'jumlah' : 'berat'}';
                  }
                  final num? val = num.tryParse(v);
                  if (val == null || val <= 0) return 'Nilai harus lebih dari 0';
                  return null;
                },
              ),
              if (isPerItemService && sizeType != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Ukuran dipilih: $sizeType',
                      style: const TextStyle(color: Colors.grey)),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: pickDateIn,
                      child: Text(dateIn == null
                          ? 'Tanggal Masuk'
                          : 'Masuk: ${DateFormat('dd/MM/yyyy').format(dateIn!)}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: pickDateOut,
                      child: Text(dateOut == null
                          ? 'Tanggal Diambil'
                          : 'Ambil: ${DateFormat('dd/MM/yyyy').format(dateOut!)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: addOrUpdateOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                ),
                child: const Text('Simpan Layanan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
