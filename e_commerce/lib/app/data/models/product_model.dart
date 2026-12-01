import 'package:hive_ce/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final int price;

  @HiveField(4)
  final double rating;

  @HiveField(5)
  final int reviewCount;

  @HiveField(6)
  final String imageUrl;

  @HiveField(7)
  final String description;

  @HiveField(8)
  final bool isFavorite;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.imageUrl,
    this.reviewCount = 0,
    this.description = '',
    this.isFavorite = false,
  });

  // Format harga ke Rupiah.
  String get formattedPrice {
    final formatted = price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp $formatted';
  }

  // DummyJSON mengirim harga dalam USD; pertahankan konversi Sesi 06.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final rawRating = json['rating'];
    final rawReviews = json['reviews'];

    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: (json['title'] ?? json['name'] ?? 'Produk tanpa nama').toString(),
      category: (json['category'] ?? 'Uncategorized').toString(),
      price: rawPrice is num ? (rawPrice * 15000).round() : 0,
      rating: rawRating is num ? rawRating.toDouble() : 0.0,
      reviewCount: rawReviews is List
          ? rawReviews.length
          : (json['reviewCount'] is num
                ? (json['reviewCount'] as num).toInt()
                : 0),
      imageUrl: (json['thumbnail'] ?? json['imageUrl'] ?? json['image'] ?? '')
          .toString(),
      description: (json['description'] ?? '').toString(),
      isFavorite: json['isFavorite'] == true,
    );
  }

  // Dipertahankan untuk kompatibilitas dengan Cart dan Checkout.
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    final rawPrice = map['price']?.toString() ?? '0';

    return ProductModel(
      id: map['id']?.toString() ?? '',
      name: (map['name'] ?? map['title'] ?? 'Produk tanpa nama').toString(),
      category: (map['category'] ?? 'Uncategorized').toString(),
      price: int.tryParse(rawPrice.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      imageUrl: (map['imageUrl'] ?? map['image'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      isFavorite: map['isFavorite'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrl': imageUrl,
      'description': description,
      'isFavorite': isFavorite,
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? category,
    int? price,
    double? rating,
    int? reviewCount,
    String? imageUrl,
    String? description,
    bool? isFavorite,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
