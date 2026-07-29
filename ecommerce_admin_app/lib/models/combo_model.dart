import 'product_model.dart';

class ComboModel {
  final String id;
  final String title;
  final String description;
  final String image;
  final List<ProductModel> products;
  final double price;
  final double? originalPrice;
  final bool isActive;

  ComboModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.products,
    required this.price,
    this.originalPrice,
    required this.isActive,
  });

  factory ComboModel.fromJson(Map<String, dynamic> json) {
    final id = (json['_id'] ?? json['id'] ?? '')?.toString() ?? '';
    final title = (json['title'] ?? '')?.toString() ?? '';
    final description = (json['description'] ?? '')?.toString() ?? '';
    final image = (json['image'] ?? '')?.toString() ?? '';
    
    double price = 0.0;
    try {
      if (json['price'] != null) {
        price = (json['price'] as num).toDouble();
      }
    } catch (_) {}

    double? originalPrice;
    try {
      if (json['originalPrice'] != null) {
        originalPrice = (json['originalPrice'] as num).toDouble();
      }
    } catch (_) {}

    final isActive = json['isActive'] == true || json['isActive']?.toString() == 'true';

    List<ProductModel> productsList = [];
    if (json['products'] != null && json['products'] is List) {
      productsList = (json['products'] as List)
          .map((p) => p is Map<String, dynamic> ? ProductModel.fromJson(p) : null)
          .whereType<ProductModel>()
          .toList();
    }

    return ComboModel(
      id: id,
      title: title,
      description: description,
      image: image,
      products: productsList,
      price: price,
      originalPrice: originalPrice,
      isActive: isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'image': image,
      'products': products.map((p) => p.id).toList(),
      'price': price,
      'originalPrice': originalPrice,
      'isActive': isActive,
    };
  }

  ComboModel copyWith({
    String? id,
    String? title,
    String? description,
    String? image,
    List<ProductModel>? products,
    double? price,
    double? originalPrice,
    bool? isActive,
  }) {
    return ComboModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      products: products ?? this.products,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      isActive: isActive ?? this.isActive,
    );
  }
}
