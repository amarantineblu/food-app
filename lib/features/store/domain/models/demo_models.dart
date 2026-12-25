import 'dart:typed_data';

class DemoProduct {
  //Constructor
  const DemoProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.image,
    this.imageBytes,
  });

  // Properties
  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String image;
  final Uint8List? imageBytes;

  DemoProduct copyWith({
    String? name,
    String? description,
    String? category,
    double? price,
    String? image,
    Uint8List? imageBytes,
  }) {
    return DemoProduct(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      image: image ?? this.image,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }
}

class DemoUser {
  DemoUser({
    required this.name,
    required this.email,
    required this.role,
    this.isActive = true,
  });

  final String name;
  final String email;
  String role;
  bool isActive;


}

class DemoOrderLine {
  const DemoOrderLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final int quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;
}

class DemoOrder {
  DemoOrder({
    required this.number,
    required this.lines,
    required this.address,
    required this.phone,
    required this.createdAt,
    required this.paymentReference,
    this.status = 'Paid via Paystack',
  });

  final String number;
  final List<DemoOrderLine> lines;
  final String address;
  final String phone;
  final DateTime createdAt;
  final String paymentReference;
  String status;

  double get total => lines.fold(0, (sum, line) => sum + line.total);
}
