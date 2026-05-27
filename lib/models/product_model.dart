import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool isFeatured;
  final bool isTrending;
  final List<String> sizes;
  final List<String> colors;
  final int stockQuantity;
  final DateTime? createdAt;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isFeatured = false,
    this.isTrending = false,
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.colors = const ['Black', 'White', 'Gold'],
    this.stockQuantity = 10,
    this.createdAt,
  });

  factory Product.fromMap(Map<String, dynamic> map, String docId) {
    return Product(
      id: docId,
      title: map['productName'] ?? map['title'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      category: map['category'] ?? '',
      isFeatured: map['isFeatured'] ?? false,
      isTrending: map['isTrending'] ?? false,
      sizes: List<String>.from(map['sizes'] ?? ['S', 'M', 'L', 'XL']),
      colors: List<String>.from(map['colors'] ?? ['Black', 'White', 'Gold']),
      stockQuantity: map['stockQuantity'] ?? 10,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productName': title,
      'title': title,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'isFeatured': isFeatured,
      'isTrending': isTrending,
      'sizes': sizes,
      'colors': colors,
      'stockQuantity': stockQuantity,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
