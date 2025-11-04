import 'package:flutter/material.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final List<Map<String, String>> customers = [];
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  void addCustomer() {
    if (nameController.text.isNotEmpty && phoneController.text.isNotEmpty) {
      setState(() {
        customers.add({
          'name': nameController.text,
          'phone': phoneController.text,
        });
      });
      nameController.clear();
      phoneController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Nama Pelanggan'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: phoneController,
            decoration: const InputDecoration(labelText: 'Nomor HP'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: addCustomer,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0)),
            child: const Text('Tambah Pelanggan', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: customers.length,
              itemBuilder: (context, index) {
                final c = customers[index];
                return Card(
                  child: ListTile(
                    title: Text(c['name']!),
                    subtitle: Text('HP: ${c['phone']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => setState(() => customers.removeAt(index)),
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
