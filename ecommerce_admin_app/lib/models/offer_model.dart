import 'product_model.dart';

class OfferModel {
  final String id;
  final String heading;
  final String description;
  final String image;
  final List<ProductModel> products;
  final String offerId;
  final String? discount;
  final String? code;
  final DateTime? validTill;
  final bool isActive;

  OfferModel({
    required this.id,
    required this.heading,
    required this.description,
    required this.image,
    required this.products,
    required this.offerId,
    this.discount,
    this.code,
    this.validTill,
    required this.isActive,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final id = (json['_id'] ?? json['id'] ?? '')?.toString() ?? '';
    final heading = (json['offerHeading'] ?? json['heading'] ?? '')?.toString() ?? '';
    final description = (json['description'] ?? '')?.toString() ?? '';
    final image = (json['image'] ?? '')?.toString() ?? '';
    final offerId = (json['offerId'] ?? '')?.toString() ?? '';
    final discount = json['discount']?.toString();
    final code = json['code']?.toString();
    
    DateTime? validTill;
    if (json['validTill'] != null) {
      try {
        validTill = DateTime.parse(json['validTill'].toString());
      } catch (_) {}
    }

    final isActive = json['isActive'] == true || json['isActive']?.toString() == 'true';

    List<ProductModel> productsList = [];
    if (json['offerProducts'] != null && json['offerProducts'] is List) {
      productsList = (json['offerProducts'] as List)
          .map((p) => p is Map<String, dynamic> ? ProductModel.fromJson(p) : null)
          .whereType<ProductModel>()
          .toList();
    }

    return OfferModel(
      id: id,
      heading: heading,
      description: description,
      image: image,
      products: productsList,
      offerId: offerId,
      discount: discount,
      code: code,
      validTill: validTill,
      isActive: isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'offerHeading': heading,
      'description': description,
      'image': image,
      'offerProducts': products.map((p) => p.id).toList(),
      'offerId': offerId,
      'discount': discount,
      'code': code,
      'validTill': validTill?.toIso8601String(),
      'isActive': isActive,
    };
  }

  OfferModel copyWith({
    String? id,
    String? heading,
    String? description,
    String? image,
    List<ProductModel>? products,
    String? offerId,
    String? discount,
    String? code,
    DateTime? validTill,
    bool? isActive,
  }) {
    return OfferModel(
      id: id ?? this.id,
      heading: heading ?? this.heading,
      description: description ?? this.description,
      image: image ?? this.image,
      products: products ?? this.products,
      offerId: offerId ?? this.offerId,
      discount: discount ?? this.discount,
      code: code ?? this.code,
      validTill: validTill ?? this.validTill,
      isActive: isActive ?? this.isActive,
    );
  }
}
