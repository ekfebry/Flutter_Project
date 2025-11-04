class Order {
  final String id;
  final String customerName;
  final String serviceType;
  final double weight;
  final double price;
  String status;
  final DateTime date;

  Order({
    required this.id,
    required this.customerName,
    required this.serviceType,
    required this.weight,
    required this.price,
    required this.status,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'serviceType': serviceType,
        'weight': weight,
        'price': price,
        'status': status,
        'date': date.toIso8601String(),
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'],
        customerName: json['customerName'],
        serviceType: json['serviceType'],
        weight: json['weight'],
        price: json['price'],
        status: json['status'],
        date: DateTime.parse(json['date']),
      );
}
