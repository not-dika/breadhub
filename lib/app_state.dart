import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'models.dart';
import 'db_helper.dart';
import 'theme.dart';

class AppState extends ChangeNotifier {
  final DbHelper _dbHelper = DbHelper();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  User? _currentUser;
  Bakery? _currentBakery; // If logged in as owner
  Bakery? _selectedBakery; // Currently viewed bakery by customer

  List<Bakery> _bakeries = [];
  List<BakeryItem> _items = []; // Items for currently selected or owner bakery
  List<BakeryItem> _allItems = []; // All items across all bakeries
  List<CartItem> _cart = [];
  List<OrderModel> _orders = [];
  final Set<int> _favoriteBakeryIds = {};

  bool _isLoading = true;
  double _userLat = -7.7956; // Default: Malioboro / Yogyakarta Center
  double _userLng = 110.3695;
  String _userAddress = 'Jl. Malioboro No. 12, Danurejan, Yogyakarta';

  int _selectedCustomerTabIndex = 0;
  int _selectedOwnerTabIndex = 0;
  bool _shouldOpenAddItemDialog = false;

  User? get currentUser => _currentUser;
  Bakery? get currentBakery => _currentBakery;
  Bakery? get selectedBakery => _selectedBakery;
  List<Bakery> get bakeries => _bakeries;
  List<BakeryItem> get items => _items;
  List<BakeryItem> get allItems => _allItems;
  List<CartItem> get cart => _cart;
  List<OrderModel> get orders => _orders;
  Set<int> get favoriteBakeryIds => _favoriteBakeryIds;
  bool get isLoading => _isLoading;
  double get userLat => _userLat;
  double get userLng => _userLng;
  String get userAddress => _userAddress;
  int get selectedCustomerTabIndex => _selectedCustomerTabIndex;
  int get selectedOwnerTabIndex => _selectedOwnerTabIndex;
  bool get shouldOpenAddItemDialog => _shouldOpenAddItemDialog;

  void setCustomerTabIndex(int index) {
    _selectedCustomerTabIndex = index;
    notifyListeners();
  }

  void setOwnerTabIndex(int index, {bool openAddItem = false}) {
    _selectedOwnerTabIndex = index;
    _shouldOpenAddItemDialog = openAddItem;
    notifyListeners();
  }

  void consumeOpenAddItemDialogFlag() {
    _shouldOpenAddItemDialog = false;
  }

  // Currency Formatter helper
  static String formatIDR(double amount) {
    final str = amount.toInt().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp ${buffer.toString()}';
  }

  // Pricing Helpers
  double get cartSubtotal {
    double sub = 0;
    for (var item in _cart) {
      sub += item.price * item.quantity;
    }
    return sub;
  }

  // Distance-based dynamic delivery cost calculation (Base 5,000 IDR + 3,000 IDR/km, rounded to 1,000 IDR)
  double getDeliveryFeeForBakery(Bakery? bakery) {
    if (bakery == null) return 12000.0;
    final distanceKm = getDistanceToBakery(bakery);
    final rawFee = 5000.0 + (distanceKm * 1000.0);
    final roundedFee = (rawFee / 1000.0).round() * 1000.0;
    return roundedFee.clamp(5000.0, 50000.0);
  }

  double get deliveryFee {
    if (_cart.isEmpty) return 0.0;
    Bakery? bakery = _selectedBakery;
    if (bakery == null && _cart.isNotEmpty) {
      final cartBakeryId = currentCartBakeryId;
      if (cartBakeryId != null) {
        final matches = _bakeries.where((b) => b.id == cartBakeryId);
        if (matches.isNotEmpty) bakery = matches.first;
      }
    }
    bakery ??= _bakeries.isNotEmpty ? _bakeries.first : null;
    return getDeliveryFeeForBakery(bakery);
  }

  double get cartTotal => cartSubtotal + deliveryFee;

  final Map<String, String> _memoryStorage = {};

  Future<String?> _readStorage(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } catch (_) {
      return _memoryStorage[key];
    }
  }

  Future<void> _writeStorage(String key, String value) async {
    _memoryStorage[key] = value;
    try {
      await _secureStorage.write(key: key, value: value);
    } catch (_) {}
  }

  Future<void> _deleteStorage(String key) async {
    _memoryStorage.remove(key);
    try {
      await _secureStorage.delete(key: key);
    } catch (_) {}
  }

  // Calculate distance using Haversine formula (in km)
  double getDistanceToBakery(Bakery bakery) {
    var p = 0.017453292519943295;
    var c = cos;
    var a =
        0.5 -
        c((bakery.latitude - _userLat) * p) / 2 +
        c(_userLat * p) *
            c(bakery.latitude * p) *
            (1 - c((bakery.longitude - _userLng) * p)) /
            2;
    return 12742 * asin(sqrt(a));
  }

  static String formatDistance(double km) {
    if (km < 1.0) {
      return '${(km * 1000).round()} m away';
    }
    return '${km.toStringAsFixed(1)} km away';
  }

  static Future<String> reverseGeocodeStreet(double lat, double lng) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );
      final response = await http
          .get(
            url,
            headers: {'User-Agent': 'BreadHubApp/1.0 (contact@breadhub.com)'},
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data['address'] as Map<String, dynamic>?;
        if (address != null) {
          final road =
              address['road'] ??
              address['pedestrian'] ??
              address['suburb'] ??
              address['village'] ??
              address['neighbourhood'] ??
              address['residential'];
          final city =
              address['city'] ??
              address['town'] ??
              address['county'] ??
              address['state_district'] ??
              'Yogyakarta';
          final houseNumber = address['house_number'] ?? '';

          if (road != null && road.toString().isNotEmpty) {
            final houseStr = houseNumber.isNotEmpty ? ' No. $houseNumber' : '';
            return '$road$houseStr, $city';
          } else if (data['display_name'] != null) {
            final parts = (data['display_name'] as String).split(',');
            if (parts.length >= 2) {
              return '${parts[0].trim()}, ${parts[1].trim()}';
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Real reverse geocode HTTP error: $e');
    }
    return getStreetAddressFromCoordinates(lat, lng);
  }

  static String getStreetAddressFromCoordinates(double lat, double lng) {
    var p = 0.017453292519943295;
    var c = cos;
    double dist(double l1, double n1) {
      var a =
          0.5 -
          c((lat - l1) * p) / 2 +
          c(l1 * p) * c(lat * p) * (1 - c((lng - n1) * p)) / 2;
      return 12742 * asin(sqrt(a));
    }

    if (dist(-7.8188, 110.3702) < 2.0) {
      return 'Jl. Prawirotaman No. 30, Mergangsan, Yogyakarta';
    }
    if (dist(-7.7421, 110.3725) < 3.0) {
      return 'Jl. Palagan Tentara Pelajar No. 68, Sleman, Yogyakarta';
    }
    if (dist(-7.7792, 110.3751) < 2.0) {
      return 'Jl. C. Simanjuntak No. 41, Terban, Gondokusuman, Yogyakarta';
    }
    if (dist(-7.7828, 110.3912) < 2.0) {
      return 'Jl. LPP No. 1, Gondokusuman, Yogyakarta';
    }
    if (dist(-7.7650, 110.3800) < 2.5) {
      return 'Jl. Seturan Raya No. 15, Depok, Sleman, Yogyakarta';
    }

    return 'Jl. Malioboro No. 12, Danurejan, Yogyakarta';
  }

  static Map<String, double> geocodeAddressToCoordinates(String address) {
    final lower = address.toLowerCase();
    if (lower.contains('prawirotaman')) {
      return {'lat': -7.8188, 'lng': 110.3702};
    }
    if (lower.contains('palagan')) {
      return {'lat': -7.7421, 'lng': 110.3725};
    }
    if (lower.contains('simanjuntak') || lower.contains('terban')) {
      return {'lat': -7.7792, 'lng': 110.3751};
    }
    if (lower.contains('lpp')) {
      return {'lat': -7.7828, 'lng': 110.3912};
    }
    if (lower.contains('seturan')) {
      return {'lat': -7.7650, 'lng': 110.3800};
    }
    if (lower.contains('kaliurang') || lower.contains('jakal')) {
      return {'lat': -7.7300, 'lng': 110.3850};
    }
    if (lower.contains('gejayan') || lower.contains('afandi')) {
      return {'lat': -7.7700, 'lng': 110.3900};
    }
    if (lower.contains('malioboro')) {
      return {'lat': -7.7956, 'lng': 110.3695};
    }

    final hash = address.hashCode.abs();
    final offsetLat = ((hash % 100) - 50) / 2000.0;
    final offsetLng = (((hash ~/ 100) % 100) - 50) / 2000.0;
    return {'lat': -7.7956 + offsetLat, 'lng': 110.3695 + offsetLng};
  }

  void setUserAddress(String address, {double? lat, double? lng}) {
    _userAddress = address;
    if (lat != null && lng != null) {
      _userLat = lat;
      _userLng = lng;
    } else {
      final coords = geocodeAddressToCoordinates(address);
      _userLat = coords['lat']!;
      _userLng = coords['lng']!;
    }
    _bakeries.sort(
      (a, b) => getDistanceToBakery(a).compareTo(getDistanceToBakery(b)),
    );
    notifyListeners();
  }

  // Live GPS Location Detection
  Future<bool> fetchUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _userAddress = getStreetAddressFromCoordinates(_userLat, _userLng);
        notifyListeners();
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _userAddress = getStreetAddressFromCoordinates(_userLat, _userLng);
          notifyListeners();
          return false;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _userAddress = getStreetAddressFromCoordinates(_userLat, _userLng);
        notifyListeners();
        return false;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      _userLat = position.latitude;
      _userLng = position.longitude;
      _userAddress = await reverseGeocodeStreet(_userLat, _userLng);
      _bakeries.sort(
        (a, b) => getDistanceToBakery(a).compareTo(getDistanceToBakery(b)),
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('GPS fetch error: $e');
      _userAddress = getStreetAddressFromCoordinates(_userLat, _userLng);
      notifyListeners();
      return false;
    }
  }

  // Initialize and check session
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await fetchUserLocation();
      await checkSession();
      await loadAllBakeries();
      await loadAllItems();
      await loadFavorites();
      await loadCart();
      await loadOrders();
    } catch (e) {
      debugPrint('AppState initialization error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Restore session from Secure Storage
  Future<void> checkSession() async {
    try {
      final userIdStr = await _readStorage('userId');
      if (userIdStr != null) {
        final db = await _dbHelper.database;
        final userId = int.tryParse(userIdStr);
        if (userId != null) {
          final List<Map<String, dynamic>> maps = await db.query(
            'users',
            where: 'id = ?',
            whereArgs: [userId],
          );
          if (maps.isNotEmpty) {
            _currentUser = User.fromMap(maps.first);
            if (_currentUser!.role == 'owner') {
              await loadOwnerBakery();
            } else {
              await loadAllBakeries();
            }
            await loadFavorites();
            await loadCart();
            await loadOrders();
          }
        }
      }
    } catch (e) {
      debugPrint('checkSession error: $e');
    }
  }

  // Login
  Future<bool> login(String email, String password) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (maps.isNotEmpty) {
        _currentUser = User.fromMap(maps.first);
        await _writeStorage('userId', _currentUser!.id.toString());

        if (_currentUser!.role == 'owner') {
          await loadOwnerBakery();
        } else {
          await loadAllBakeries();
        }

        await loadFavorites();
        await loadCart();
        await loadOrders();
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('login error: $e');
    }
    return false;
  }

  // Register a User (Customer or Bakery Owner)
  Future<bool> register(
    String name,
    String email,
    String password, {
    String role = 'customer',
    String phone = '',
    String bakeryName = '',
    String bakeryAddress = '',
    double bakeryLat = -7.7956,
    double bakeryLng = 110.3695,
  }) async {
    try {
      final db = await _dbHelper.database;
      final userId = await db.insert('users', {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'phone': phone,
        'address': role == 'owner' ? bakeryAddress : '',
        'latitude': _userLat,
        'longitude': _userLng,
      });

      if (role == 'owner' && bakeryName.isNotEmpty) {
        await db.insert('bakeries', {
          'name': bakeryName,
          'description': 'Freshly artisan baked goods in Yogyakarta.',
          'imageUrl':
              'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600&auto=format&fit=crop&q=80',
          'status': 'open',
          'address': bakeryAddress.isNotEmpty ? bakeryAddress : 'Yogyakarta',
          'latitude': bakeryLat,
          'longitude': bakeryLng,
          'ownerId': userId,
          'rating': 5.0,
          'deliveryTimeMinutes': '15-20 min',
        });
      }

      await login(email, password);
      return true;
    } catch (e) {
      debugPrint('register error: $e');
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _currentUser = null;
    _currentBakery = null;
    _selectedBakery = null;
    _selectedCustomerTabIndex = 0;
    _selectedOwnerTabIndex = 0;
    await _deleteStorage('userId');
    _cart = [];
    _orders = [];
    _favoriteBakeryIds.clear();
    notifyListeners();
  }

  // Load All Bakeries for Customer Explore
  Future<void> loadAllBakeries() async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query('bakeries');
      _bakeries = maps.map((m) => Bakery.fromMap(m)).toList();

      // Sort by distance (nearest first)
      _bakeries.sort(
        (a, b) => getDistanceToBakery(a).compareTo(getDistanceToBakery(b)),
      );

      if (_bakeries.isNotEmpty && _selectedBakery == null) {
        _selectedBakery = _bakeries.first;
        await loadItemsForBakery(_selectedBakery!.id!);
      }
      await loadAllItems();
      notifyListeners();
    } catch (e) {
      debugPrint('loadAllBakeries error: $e');
    }
  }

  // Load Owner Bakery
  Future<void> loadOwnerBakery() async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'bakeries',
        where: 'ownerId = ?',
        whereArgs: [_currentUser?.id ?? 2],
      );
      if (maps.isNotEmpty) {
        _currentBakery = Bakery.fromMap(maps.first);
      } else {
        final List<Map<String, dynamic>> firstBakery = await db.query(
          'bakeries',
          limit: 1,
        );
        if (firstBakery.isNotEmpty) {
          _currentBakery = Bakery.fromMap(firstBakery.first);
        }
      }
      if (_currentBakery != null) {
        await loadItemsForBakery(_currentBakery!.id!);
      }
    } catch (e) {
      debugPrint('loadOwnerBakery error: $e');
    }
  }

  // Select Bakery for Customer Store Page
  Future<void> selectBakery(Bakery bakery) async {
    _selectedBakery = bakery;
    await loadItemsForBakery(bakery.id!);
    notifyListeners();
  }

  // Load Favorite Bakeries for current user
  Future<void> loadFavorites() async {
    if (_currentUser?.id == null) {
      _favoriteBakeryIds.clear();
      notifyListeners();
      return;
    }
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'favorite_bakeries',
        where: 'userId = ?',
        whereArgs: [_currentUser!.id],
      );
      _favoriteBakeryIds.clear();
      for (var map in maps) {
        if (map['bakeryId'] != null) {
          _favoriteBakeryIds.add(map['bakeryId'] as int);
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('loadFavorites error: $e');
    }
  }

  // Toggle Bakery Favoriting (Persistent in Database)
  Future<void> toggleFavoriteBakery(int bakeryId) async {
    if (_currentUser?.id == null) return;
    final userId = _currentUser!.id!;
    final db = await _dbHelper.database;

    if (_favoriteBakeryIds.contains(bakeryId)) {
      _favoriteBakeryIds.remove(bakeryId);
      await db.delete(
        'favorite_bakeries',
        where: 'userId = ? AND bakeryId = ?',
        whereArgs: [userId, bakeryId],
      );
    } else {
      _favoriteBakeryIds.add(bakeryId);
      await db.insert('favorite_bakeries', {
        'userId': userId,
        'bakeryId': bakeryId,
      });
    }
    notifyListeners();
  }

  // Load Items for specific bakery
  Future<void> loadItemsForBakery(int bakeryId) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'bakery_items',
        where: 'bakeryId = ?',
        whereArgs: [bakeryId],
      );
      _items = maps.map((m) => BakeryItem.fromMap(m)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('loadItemsForBakery error: $e');
    }
  }

  // Load All Items across all bakeries
  Future<void> loadAllItems() async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query('bakery_items');
      _allItems = maps.map((m) => BakeryItem.fromMap(m)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('loadAllItems error: $e');
    }
  }

  // Toggle Shop Status (Open/Closed)
  Future<void> toggleBakeryStatus() async {
    if (_currentBakery == null) return;
    final db = await _dbHelper.database;
    final newStatus = _currentBakery!.status == 'open' ? 'closed' : 'open';

    await db.update(
      'bakeries',
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [_currentBakery!.id],
    );

    _currentBakery = Bakery(
      id: _currentBakery!.id,
      name: _currentBakery!.name,
      description: _currentBakery!.description,
      imageUrl: _currentBakery!.imageUrl,
      status: newStatus,
      address: _currentBakery!.address,
      latitude: _currentBakery!.latitude,
      longitude: _currentBakery!.longitude,
      ownerId: _currentBakery!.ownerId,
      rating: _currentBakery!.rating,
      deliveryTimeMinutes: _currentBakery!.deliveryTimeMinutes,
    );
    await loadAllBakeries();
    notifyListeners();
  }

  // Update Bakery Profile Details
  Future<void> updateBakeryDetails({
    required String name,
    required String description,
    required String address,
    required String imageUrl,
    double? latitude,
    double? longitude,
  }) async {
    if (_currentBakery == null) return;
    final db = await _dbHelper.database;
    final updateMap = <String, dynamic>{
      'name': name,
      'description': description,
      'address': address,
      'imageUrl': imageUrl,
    };
    if (latitude != null) updateMap['latitude'] = latitude;
    if (longitude != null) updateMap['longitude'] = longitude;

    await db.update(
      'bakeries',
      updateMap,
      where: 'id = ?',
      whereArgs: [_currentBakery!.id],
    );
    await loadOwnerBakery();
    await loadAllBakeries();
  }

  // Update Customer Profile
  Future<void> updateUserProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    if (_currentUser == null) return;
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'name': name, 'email': email, 'phone': phone, 'address': address},
      where: 'id = ?',
      whereArgs: [_currentUser!.id],
    );
    _currentUser = User(
      id: _currentUser!.id,
      name: name,
      email: email,
      role: _currentUser!.role,
      phone: phone,
      address: address,
      latitude: _currentUser!.latitude,
      longitude: _currentUser!.longitude,
    );
    _userAddress = address;
    notifyListeners();
  }

  // Bakery Item CRUD - Add Item
  Future<void> addItem(BakeryItem item) async {
    try {
      final db = await _dbHelper.database;
      final bakeryId = _currentBakery?.id ?? 1;
      await db.insert(
        'bakery_items',
        item.copyWith(bakeryId: bakeryId).toMap(),
      );
      await loadItemsForBakery(bakeryId);
    } catch (e) {
      debugPrint('addItem error: $e');
    }
  }

  // Bakery Item CRUD - Update Item
  Future<void> updateItem(BakeryItem item) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'bakery_items',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
      final bakeryId = _currentBakery?.id ?? item.bakeryId;
      await loadItemsForBakery(bakeryId);
    } catch (e) {
      debugPrint('updateItem error: $e');
    }
  }

  // Bakery Item CRUD - Delete Item
  Future<void> deleteItem(int itemId) async {
    try {
      final db = await _dbHelper.database;
      await db.delete('bakery_items', where: 'id = ?', whereArgs: [itemId]);
      final bakeryId = _currentBakery?.id ?? 1;
      await loadItemsForBakery(bakeryId);
    } catch (e) {
      debugPrint('deleteItem error: $e');
    }
  }

  // Load Cart
  Future<void> loadCart() async {
    try {
      if (_currentUser?.id == null) {
        _cart = [];
        notifyListeners();
        return;
      }
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> results = await db.rawQuery(
        '''
        SELECT c.id, c.userId, c.itemId, c.quantity, c.specialNotes, i.name, i.price, i.imageUrl, i.bakeryId
        FROM cart_items c
        JOIN bakery_items i ON c.itemId = i.id
        WHERE c.userId = ?
      ''',
        [_currentUser!.id],
      );

      _cart = results
          .map((m) => CartItem.fromMap(m, bakeryId: m['bakeryId'] as int?))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('loadCart error: $e');
    }
  }

  // Get current bakery ID from cart items
  int? get currentCartBakeryId {
    if (_cart.isEmpty) return null;
    return _cart.first.bakeryId;
  }

  // Safe Add to Cart with Bakery Conflict Check Prompt
  Future<bool> handleAddToCartWithBakeryCheck(
    BuildContext context,
    BakeryItem item, {
    int quantity = 1,
    String specialNotes = '',
  }) async {
    final targetBakery = _bakeries.firstWhere(
      (b) => b.id == item.bakeryId,
      orElse: () =>
          Bakery(name: 'Bakery', description: '', imageUrl: '', status: 'open'),
    );
    if (targetBakery.status.toLowerCase() != 'open') {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${targetBakery.name} is closed.'),
          backgroundColor: BreadHubTheme.errorColor,
        ),
      );
      return false;
    }

    final cartBakeryId = currentCartBakeryId;

    if (cartBakeryId != null && cartBakeryId != item.bakeryId) {
      final currentBakery = _bakeries.firstWhere(
        (b) => b.id == cartBakeryId,
        orElse: () => Bakery(
          name: 'another bakery',
          description: '',
          imageUrl: '',
          status: 'open',
        ),
      );
      final newBakery = _bakeries.firstWhere(
        (b) => b.id == item.bakeryId,
        orElse: () => Bakery(
          name: 'this bakery',
          description: '',
          imageUrl: '',
          status: 'open',
        ),
      );

      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: const [
              Icon(
                Icons.storefront_outlined,
                color: BreadHubTheme.primaryColor,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Create new order?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            'Your cart currently contains items from "${currentBakery.name}".\n\nWould you like to clear your cart and start a new order from "${newBakery.name}" instead?',
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Keep Current Cart',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BreadHubTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Order from ${newBakery.name}'),
            ),
          ],
        ),
      );

      if (confirm != true) return false;

      await clearCart();
    }

    await addToCart(item, quantity: quantity, specialNotes: specialNotes);
    return true;
  }

  // Add Item to Cart (with optional special instruction notes)
  Future<void> addToCart(
    BakeryItem item, {
    int quantity = 1,
    String specialNotes = '',
  }) async {
    try {
      if (_currentUser?.id == null) return;
      final db = await _dbHelper.database;
      final index = _cart.indexWhere((c) => c.itemId == item.id);

      if (index >= 0) {
        final existing = _cart[index];
        final newQty = existing.quantity + quantity;
        final notes = specialNotes.isNotEmpty
            ? specialNotes
            : existing.specialNotes;
        await db.update(
          'cart_items',
          {'quantity': newQty, 'specialNotes': notes},
          where: 'id = ?',
          whereArgs: [existing.id],
        );
      } else {
        await db.insert('cart_items', {
          'userId': _currentUser!.id,
          'itemId': item.id,
          'quantity': quantity,
          'specialNotes': specialNotes,
        });
      }
      await loadCart();
    } catch (e) {
      debugPrint('addToCart error: $e');
    }
  }

  // Update Cart Quantity
  Future<void> updateCartQuantity(int cartItemId, int newQuantity) async {
    try {
      final db = await _dbHelper.database;
      if (newQuantity <= 0) {
        await db.delete('cart_items', where: 'id = ?', whereArgs: [cartItemId]);
      } else {
        await db.update(
          'cart_items',
          {'quantity': newQuantity},
          where: 'id = ?',
          whereArgs: [cartItemId],
        );
      }
      await loadCart();
    } catch (e) {
      debugPrint('updateCartQuantity error: $e');
    }
  }

  // Clear Cart
  Future<void> clearCart() async {
    try {
      final db = await _dbHelper.database;
      if (_currentUser?.id != null) {
        await db.delete(
          'cart_items',
          where: 'userId = ?',
          whereArgs: [_currentUser!.id],
        );
      } else {
        await db.delete('cart_items');
      }
      _cart = [];
      notifyListeners();
    } catch (e) {
      debugPrint('clearCart error: $e');
    }
  }

  // Load Orders
  Future<void> loadOrders() async {
    if (_currentUser == null) {
      _orders = [];
      notifyListeners();
      return;
    }
    try {
      final db = await _dbHelper.database;
      List<Map<String, dynamic>> maps = [];
      if (_currentUser!.role == 'owner') {
        final bakeryName = _currentBakery?.name;
        if (bakeryName != null && bakeryName.isNotEmpty) {
          maps = await db.query(
            'orders',
            where: 'bakeryName = ?',
            whereArgs: [bakeryName],
            orderBy: 'id DESC',
          );
        } else {
          maps = await db.query('orders', orderBy: 'id DESC');
        }
      } else {
        maps = await db.query(
          'orders',
          where: 'userId = ?',
          whereArgs: [_currentUser!.id],
          orderBy: 'id DESC',
        );
      }
      _orders = maps.map((m) => OrderModel.fromMap(m)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('loadOrders error: $e');
    }
  }

  // Place Order
  Future<bool> placeOrder({
    required String specialNotes,
    required String deliveryAddress,
    required String paymentMethod,
  }) async {
    if (_cart.isEmpty) return false;
    try {
      final db = await _dbHelper.database;
      final itemsJson = jsonEncode(
        _cart
            .map(
              (c) => {
                'itemId': c.itemId,
                'quantity': c.quantity,
                'name': c.name,
                'price': c.price,
                'imageUrl': c.imageUrl,
                'specialNotes': c.specialNotes,
              },
            )
            .toList(),
      );

      await db.insert('orders', {
        'userId': _currentUser?.id,
        'customerName': _currentUser?.name ?? 'Marcus Thorne',
        'itemsJson': itemsJson,
        'total': cartTotal,
        'deliveryFee': deliveryFee,
        'status': 'Pending',
        'specialNotes': specialNotes,
        'deliveryAddress': deliveryAddress.isNotEmpty
            ? deliveryAddress
            : _userAddress,
        'paymentMethod': paymentMethod,
        'timestamp': DateTime.now().toIso8601String(),
        'bakeryName': _selectedBakery?.name ?? 'Via Via Bakery & Cafe',
      });

      await clearCart();
      await loadOrders();
      return true;
    } catch (e) {
      debugPrint('placeOrder error: $e');
      return false;
    }
  }

  // Update Order Status (for Bakery Owners)
  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'orders',
        {'status': newStatus},
        where: 'id = ?',
        whereArgs: [orderId],
      );
      await loadOrders();
    } catch (e) {
      debugPrint('updateOrderStatus error: $e');
    }
  }
}
