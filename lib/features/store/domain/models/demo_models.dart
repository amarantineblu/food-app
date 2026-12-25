import 'dart:typed_data';

class DemoProduct {
  const DemoProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.image,
    this.imageBytes,
    this.imageFileName,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String image;
  final Uint8List? imageBytes;
  final String? imageFileName;

  factory DemoProduct.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final price = json['price'];
    final image = json['image_url'] ?? json['image'];
    if ((id is! String && id is! num) ||
        json['name'] is! String ||
        json['description'] is! String ||
        json['category'] is! String ||
        (price is! num && price is! String)) {
      throw const FormatException('PHP returned an invalid product.');
    }
    final parsedPrice =
        price is num ? price.toDouble() : double.tryParse(price);
    if (parsedPrice == null) {
      throw const FormatException('PHP returned an invalid product price.');
    }
    return DemoProduct(
      id: id.toString(),
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      price: parsedPrice,
      image: image is String ? image : '',
    );
  }

  DemoProduct copyWith({
    String? name,
    String? description,
    String? category,
    double? price,
    String? image,
    Uint8List? imageBytes,
    String? imageFileName,
  }) {
    return DemoProduct(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      image: image ?? this.image,
      imageBytes: imageBytes ?? this.imageBytes,
      imageFileName: imageFileName ?? this.imageFileName,
    );
  }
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
