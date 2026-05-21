part of '../app/earth_sweets_app.dart';

class Product {
  const Product({
    this.id = 0,
    this.slug = 'gur-cube',
    required this.name,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.image,
    this.badge,
    this.description =
        'EarthSweets Gur Cube is made from 100% pure sugarcane juice. It is natural, unrefined and free from chemicals, preservatives and additives. Perfect for daily use.',
    this.category = 'Jaggery & Gur',
    this.stock = 0,
    this.sold = 0,
  });

  final int id;
  final String slug;
  final String name;
  final double price;
  final double rating;
  final int reviews;
  final String image;
  final String? badge;
  final String description;
  final String category;
  final int stock;
  final int sold;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImage = (json['image'] ?? json['image_url'] ?? '').toString();
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug']?.toString() ?? 'gur-cube',
      name: (json['name'] ?? json['name_en'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.7,
      reviews: (json['reviews'] as num?)?.toInt() ?? 12,
      image: _imageSource(rawImage),
      badge: json['badge']?.toString().isEmpty ?? true
          ? null
          : json['badge']?.toString(),
      description: (json['description'] ?? json['description_en'] ?? '')
          .toString(),
      category: (json['category'] ?? json['category_name'] ?? '').toString(),
      stock:
          (json['stock'] as num?)?.toInt() ??
          (json['stock_qty'] as num?)?.toInt() ??
          0,
      sold:
          (json['sold'] as num?)?.toInt() ??
          (json['total_sold'] as num?)?.toInt() ??
          0,
    );
  }

  static String _imageSource(String value) {
    if (value.isEmpty) return Assets.pCube;
    if (value.startsWith('http') || value.startsWith('assets/')) return value;
    if (value.startsWith('/')) return '${ApiService.apiOrigin}$value';
    return '${ApiService.apiOrigin}/uploads/products/${value.split('/').last}';
  }
}
