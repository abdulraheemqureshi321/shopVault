class OrderModel {
  final String id;
  final String orderNumber;
  final List<OrderItemModel> items;
  final OrderAddress shippingAddress;
  final String paymentMethod;
  final double itemsPrice;
  final double shippingPrice;
  final double taxPrice;
  final double totalPrice;
  final bool isPaid;
  final String status;
  final String trackingNumber;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    this.items = const [],
    required this.shippingAddress,
    this.paymentMethod = 'cod',
    this.itemsPrice = 0,
    this.shippingPrice = 0,
    this.taxPrice = 0,
    this.totalPrice = 0,
    this.isPaid = false,
    this.status = 'pending',
    this.trackingNumber = '',
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['_id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      items: json['items'] != null
          ? (json['items'] as List).map((i) => OrderItemModel.fromJson(i)).toList()
          : [],
      shippingAddress: OrderAddress.fromJson(json['shippingAddress'] ?? {}),
      paymentMethod: json['paymentMethod'] ?? 'cod',
      itemsPrice: (json['itemsPrice'] ?? 0).toDouble(),
      shippingPrice: (json['shippingPrice'] ?? 0).toDouble(),
      taxPrice: (json['taxPrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      isPaid: json['isPaid'] ?? false,
      status: json['status'] ?? 'pending',
      trackingNumber: json['trackingNumber'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Pending';
      case 'confirmed': return 'Confirmed';
      case 'processing': return 'Processing';
      case 'shipped': return 'Shipped';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      default: return status;
    }
  }

  int get statusIndex {
    const order = ['pending', 'confirmed', 'processing', 'shipped', 'delivered'];
    return order.indexOf(status).clamp(0, 4);
  }
}

class OrderItemModel {
  final String productId;
  final String name;
  final String image;
  final double price;
  final int quantity;
  final String size;
  final String color;

  OrderItemModel({
    required this.productId,
    required this.name,
    this.image = '',
    required this.price,
    required this.quantity,
    this.size = '',
    this.color = '',
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['product'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
      size: json['size'] ?? '',
      color: json['color'] ?? '',
    );
  }
}

class OrderAddress {
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  OrderAddress({
    this.fullName = '',
    this.phone = '',
    this.street = '',
    this.city = '',
    this.state = '',
    this.zipCode = '',
    this.country = 'Pakistan',
  });

  factory OrderAddress.fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      fullName: json['fullName'] ?? '',
      phone: json['phone'] ?? '',
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'] ?? '',
      country: json['country'] ?? 'Pakistan',
    );
  }

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'phone': phone,
    'street': street,
    'city': city,
    'state': state,
    'zipCode': zipCode,
    'country': country,
  };

  String get formatted => '$street, $city, $state $zipCode';
}

class ReviewModel {
  final String id;
  final String userName;
  final String userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.userName,
    this.userAvatar = '',
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['_id'] ?? '',
      userName: json['userName'] ?? 'User',
      userAvatar: json['userAvatar'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }
}
