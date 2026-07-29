import 'product_model.dart';

class DealModel {
  final String id;
  final String title;
  final String description;
  final String image;
  final List<ProductModel> products;
  final String? discount;
  final bool isActive;

  DealModel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.products,
    this.discount,
    required this.isActive,
  });

  factory DealModel.fromJson(Map<String, dynamic> json) {
    final id = (json['_id'] ?? json['id'] ?? '')?.toString() ?? '';
    final title = (json['title'] ?? '')?.toString() ?? '';
    final description = (json['description'] ?? '')?.toString() ?? '';
    final image = (json['image'] ?? '')?.toString() ?? '';
    final discount = json['discount']?.toString();
    final isActive = json['isActive'] == true || json['isActive']?.toString() == 'true';

    List<ProductModel> productsList = [];
    if (json['products'] != null && json['products'] is List) {
      productsList = (json['products'] as List)
          .map((p) => p is Map<String, dynamic> ? ProductModel.fromJson(p) : null)
          .whereType<ProductModel>()
          .toList();
    }

    return DealModel(
      id: id,
      title: title,
      description: description,
      image: image,
      products: productsList,
      discount: discount,
      isActive: isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'image': image,
      'products': products.map((p) => p.id).toList(),
      'discount': discount,
      'isActive': isActive,
    };
  }

  DealModel copyWith({
    String? id,
    String? title,
    String? description,
    String? image,
    List<ProductModel>? products,
    String? discount,
    bool? isActive,
  }) {
    return DealModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      products: products ?? this.products,
      discount: discount ?? this.discount,
      isActive: isActive ?? this.isActive,
    );
  }
}
