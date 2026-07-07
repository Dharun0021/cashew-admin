class OrderItemModel {
  final String productId;
  final String productName;
  final String? productImage;
  final int quantity;
  final double price;
  final double itemTotal;

  OrderItemModel({
    required this.productId,
    required this.productName,
    this.productImage,
    required this.quantity,
    required this.price,
    required this.itemTotal,
  });

  /// Maps from backend order item JSON:
  /// { productId, productName, productImage, quantity, price, itemTotal }
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    // productId can be either a string or an object (when populated)
    String pid = '';
    if (json['productId'] is Map) {
      pid = json['productId']['_id']?.toString() ?? '';
    } else {
      pid = json['productId']?.toString() ?? '';
    }

    return OrderItemModel(
      productId: pid,
      productName: json['productName']?.toString() ?? 'Unknown Product',
      productImage: json['productImage']?.toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      itemTotal: (json['itemTotal'] as num?)?.toDouble() ??
          ((json['price'] as num?)?.toDouble() ?? 0.0) *
              ((json['quantity'] as num?)?.toInt() ?? 1),
    );
  }

  // Keep backward compatibility with 'name' key for older local usage
  String get name => productName;

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'quantity': quantity,
      'price': price,
      'itemTotal': itemTotal,
    };
  }
}

class ShippingAddressModel {
  final String fullName;
  final String phone;
  final String? email;
  final String addressLine;
  final String city;
  final String state;
  final String pincode;

  ShippingAddressModel({
    required this.fullName,
    required this.phone,
    this.email,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.pincode,
  });

  factory ShippingAddressModel.fromJson(Map<String, dynamic> json) {
    return ShippingAddressModel(
      fullName: json['fullName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      addressLine: json['addressLine']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
    );
  }

  /// Returns a formatted multi-line address string
  String get formatted {
    final parts = <String>[];
    if (addressLine.isNotEmpty) parts.add(addressLine);
    if (city.isNotEmpty || state.isNotEmpty) {
      parts.add('$city, $state');
    }
    if (pincode.isNotEmpty) parts.add('PIN: $pincode');
    return parts.join('\n');
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'addressLine': addressLine,
      'city': city,
      'state': state,
      'pincode': pincode,
    };
  }
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String date; // ISO date string from createdAt
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final double totalAmount;
  final double shippingCharges;
  final double finalAmount;
  final List<OrderItemModel> items;
  final ShippingAddressModel? shippingAddress;
  final String? deliveredAt;
  final String? cancelledAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.date,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.totalAmount,
    required this.shippingCharges,
    required this.finalAmount,
    required this.items,
    this.shippingAddress,
    this.deliveredAt,
    this.cancelledAt,
  });

  /// Alias for backward compatibility with UI code that uses `total`
  double get total => finalAmount;

  /// Maps from the backend /api/order/admin/all response.
  /// The API populates userId with { firstName, lastName, email, phone }.
  /// shippingAddress is an object { fullName, phone, email, addressLine, city, state, pincode }.
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // Parse items list
    final itemsList = json['items'] as List<dynamic>? ?? [];
    final orderItems =
        itemsList.map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>)).toList();

    // Parse populated userId for customer info
    String customerName = 'Unknown';
    String customerEmail = '';
    String customerPhone = '';

    final userId = json['userId'];
    if (userId is Map<String, dynamic>) {
      final firstName = userId['firstName']?.toString() ?? '';
      final lastName = userId['lastName']?.toString() ?? '';
      customerName = '$firstName $lastName'.trim();
      if (customerName.isEmpty) customerName = 'Unknown';
      customerEmail = userId['email']?.toString() ?? '';
      customerPhone = userId['phone']?.toString() ?? '';
    }

    // Fallback: use shippingAddress name if userId wasn't populated
    ShippingAddressModel? shippingAddr;
    if (json['shippingAddress'] is Map<String, dynamic>) {
      shippingAddr = ShippingAddressModel.fromJson(
          json['shippingAddress'] as Map<String, dynamic>);
      if (customerName == 'Unknown' && shippingAddr.fullName.isNotEmpty) {
        customerName = shippingAddr.fullName;
      }
      if (customerEmail.isEmpty && (shippingAddr.email?.isNotEmpty ?? false)) {
        customerEmail = shippingAddr.email!;
      }
      if (customerPhone.isEmpty && shippingAddr.phone.isNotEmpty) {
        customerPhone = shippingAddr.phone;
      }
    }

    return OrderModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? '',
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
      date: json['createdAt']?.toString() ?? json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      paymentStatus: json['paymentStatus']?.toString() ?? 'Pending',
      paymentMethod: json['paymentMethod']?.toString() ?? 'cod',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      shippingCharges: (json['shippingCharges'] as num?)?.toDouble() ?? 0.0,
      finalAmount: (json['finalAmount'] as num?)?.toDouble() ??
          (json['total'] as num?)?.toDouble() ??
          0.0,
      items: orderItems,
      shippingAddress: shippingAddr,
      deliveredAt: json['deliveredAt']?.toString(),
      cancelledAt: json['cancelledAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'orderNumber': orderNumber,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'createdAt': date,
      'status': status,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'totalAmount': totalAmount,
      'shippingCharges': shippingCharges,
      'finalAmount': finalAmount,
      'items': items.map((i) => i.toJson()).toList(),
      'shippingAddress': shippingAddress?.toJson(),
    };
  }

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? date,
    String? status,
    String? paymentStatus,
    String? paymentMethod,
    double? totalAmount,
    double? shippingCharges,
    double? finalAmount,
    List<OrderItemModel>? items,
    ShippingAddressModel? shippingAddress,
    String? deliveredAt,
    String? cancelledAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      date: date ?? this.date,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      totalAmount: totalAmount ?? this.totalAmount,
      shippingCharges: shippingCharges ?? this.shippingCharges,
      finalAmount: finalAmount ?? this.finalAmount,
      items: items ?? this.items,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }
}
