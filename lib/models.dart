class User {
  final int? id;
  final String name;
  final String email;
  final String role; // 'customer' or 'owner'
  final String phone;
  final String address;
  final double latitude;
  final double longitude;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.address = 'Kebayoran Baru, Jakarta',
    this.latitude = -7.7956,
    this.longitude = 110.3695,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? 'Kebayoran Baru, Jakarta',
      latitude: (map['latitude'] as num?)?.toDouble() ?? -7.7956,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 110.3695,
    );
  }
}

class Bakery {
  final int? id;
  final String name;
  final String description;
  final String imageUrl;
  final String status; // 'open' or 'closed'
  final String address;
  final double latitude;
  final double longitude;
  final int? ownerId;
  final double rating;
  final String deliveryTimeMinutes;

  Bakery({
    this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.status,
    this.address = 'Yogyakarta',
    this.latitude = -7.7956,
    this.longitude = 110.3695,
    this.ownerId,
    this.rating = 4.9,
    this.deliveryTimeMinutes = '15-25 min',
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'status': status,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      if (ownerId != null) 'ownerId': ownerId,
      'rating': rating,
      'deliveryTimeMinutes': deliveryTimeMinutes,
    };
  }

  factory Bakery.fromMap(Map<String, dynamic> map) {
    return Bakery(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      imageUrl: map['imageUrl'] as String,
      status: map['status'] as String,
      address: map['address'] as String? ?? 'Yogyakarta',
      latitude: (map['latitude'] as num?)?.toDouble() ?? -7.7956,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 110.3695,
      ownerId: map['ownerId'] as int?,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.9,
      deliveryTimeMinutes: map['deliveryTimeMinutes'] as String? ?? '15-25 min',
    );
  }
}

class BakeryItem {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool isVegan;
  final bool inStock;
  final int bakeryId;

  BakeryItem({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isVegan = false,
    this.inStock = true,
    required this.bakeryId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'isVegan': isVegan ? 1 : 0,
      'inStock': inStock ? 1 : 0,
      'bakeryId': bakeryId,
    };
  }

  factory BakeryItem.fromMap(Map<String, dynamic> map) {
    return BakeryItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      imageUrl: map['imageUrl'] as String,
      category: map['category'] as String,
      isVegan: (map['isVegan'] as int? ?? 0) == 1,
      inStock: (map['inStock'] as int? ?? 1) == 1,
      bakeryId: map['bakeryId'] as int? ?? 1,
    );
  }

  BakeryItem copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    bool? isVegan,
    bool? inStock,
    int? bakeryId,
  }) {
    return BakeryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      isVegan: isVegan ?? this.isVegan,
      inStock: inStock ?? this.inStock,
      bakeryId: bakeryId ?? this.bakeryId,
    );
  }
}

class CartItem {
  final int? id;
  final int? userId;
  final int itemId;
  final int? bakeryId;
  final int quantity;
  final String name;
  final double price;
  final String imageUrl;
  final String specialNotes;

  CartItem({
    this.id,
    this.userId,
    required this.itemId,
    this.bakeryId,
    required this.quantity,
    this.name = '',
    this.price = 0.0,
    this.imageUrl = '',
    this.specialNotes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId,
      'itemId': itemId,
      'quantity': quantity,
      'specialNotes': specialNotes,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map, {String? name, double? price, String? imageUrl, int? bakeryId}) {
    return CartItem(
      id: map['id'] as int?,
      userId: map['userId'] as int?,
      itemId: map['itemId'] as int,
      bakeryId: bakeryId ?? map['bakeryId'] as int?,
      quantity: map['quantity'] as int,
      name: name ?? map['name'] as String? ?? '',
      price: price ?? (map['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: imageUrl ?? map['imageUrl'] as String? ?? '',
      specialNotes: map['specialNotes'] as String? ?? '',
    );
  }

  CartItem copyWith({
    int? id,
    int? itemId,
    int? bakeryId,
    int? quantity,
    String? name,
    double? price,
    String? imageUrl,
    String? specialNotes,
  }) {
    return CartItem(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      bakeryId: bakeryId ?? this.bakeryId,
      quantity: quantity ?? this.quantity,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      specialNotes: specialNotes ?? this.specialNotes,
    );
  }
}

class OrderModel {
  final int? id;
  final int? userId;
  final String customerName;
  final String itemsJson; // Serialized list of CartItem maps
  final double total;
  final double deliveryFee;
  final String status; // 'Pending', 'In Prep', 'Ready', 'Completed'
  final String specialNotes;
  final String deliveryAddress;
  final String paymentMethod;
  final String timestamp;
  final String bakeryName;

  OrderModel({
    this.id,
    this.userId,
    required this.customerName,
    required this.itemsJson,
    required this.total,
    this.deliveryFee = 12000.0,
    required this.status,
    required this.specialNotes,
    this.deliveryAddress = 'Kebayoran Baru, Jakarta',
    this.paymentMethod = 'Cash on Delivery',
    required this.timestamp,
    this.bakeryName = 'Golden Crust Atelier',
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId,
      'customerName': customerName,
      'itemsJson': itemsJson,
      'total': total,
      'deliveryFee': deliveryFee,
      'status': status,
      'specialNotes': specialNotes,
      'deliveryAddress': deliveryAddress,
      'paymentMethod': paymentMethod,
      'timestamp': timestamp,
      'bakeryName': bakeryName,
    };
  }

  static double _parseDouble(dynamic value, double fallback) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as int?,
      userId: map['userId'] as int?,
      customerName: map['customerName'] as String? ?? 'Customer',
      itemsJson: map['itemsJson'] as String? ?? '[]',
      total: _parseDouble(map['total'], 0.0),
      deliveryFee: _parseDouble(map['deliveryFee'], 12000.0),
      status: map['status'] as String? ?? 'Pending',
      specialNotes: map['specialNotes'] as String? ?? '',
      deliveryAddress: map['deliveryAddress'] as String? ?? 'Kebayoran Baru, Jakarta',
      paymentMethod: map['paymentMethod'] as String? ?? 'Cash on Delivery',
      timestamp: map['timestamp'] as String? ?? DateTime.now().toIso8601String(),
      bakeryName: map['bakeryName'] as String? ?? 'Golden Crust Atelier',
    );
  }
}
