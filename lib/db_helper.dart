import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  static Database? _database;

  factory DbHelper() {
    return _instance;
  }

  DbHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'breadhub.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT UNIQUE,
        password TEXT,
        role TEXT,
        phone TEXT,
        address TEXT,
        latitude REAL,
        longitude REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE bakeries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        description TEXT,
        imageUrl TEXT,
        status TEXT,
        address TEXT,
        latitude REAL,
        longitude REAL,
        ownerId INTEGER,
        rating REAL,
        deliveryTimeMinutes TEXT,
        FOREIGN KEY (ownerId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE bakery_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        description TEXT,
        price REAL,
        imageUrl TEXT,
        category TEXT,
        isVegan INTEGER,
        inStock INTEGER,
        bakeryId INTEGER,
        FOREIGN KEY (bakeryId) REFERENCES bakeries (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        itemId INTEGER,
        quantity INTEGER,
        specialNotes TEXT,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (itemId) REFERENCES bakery_items (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        customerName TEXT,
        itemsJson TEXT,
        total REAL,
        deliveryFee REAL,
        status TEXT,
        specialNotes TEXT,
        deliveryAddress TEXT,
        paymentMethod TEXT,
        timestamp TEXT,
        bakeryName TEXT,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE favorite_bakeries (
        userId INTEGER,
        bakeryId INTEGER,
        PRIMARY KEY (userId, bakeryId),
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (bakeryId) REFERENCES bakeries (id) ON DELETE CASCADE
      )
    ''');

    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    await db.insert('users', {
      'name': 'Marcus Thorne',
      'email': 'customer@breadhub.com',
      'password': 'password123',
      'role': 'customer',
      'phone': '+62 812-3456-7890',
      'address': 'Jl. Malioboro No. 12, Danurejan, Yogyakarta',
      'latitude': -7.7956,
      'longitude': 110.3695,
    });

    final owner1Id = await db.insert('users', {
      'name': 'Chef Jean Luc',
      'email': 'owner@breadhub.com',
      'password': 'password123',
      'role': 'owner',
      'phone': '+62 811-9876-5432',
      'address': 'Jl. Prawirotaman No. 30, Mergangsan, Yogyakarta',
      'latitude': -7.8188,
      'longitude': 110.3702,
    });

    final owner2Id = await db.insert('users', {
      'name': 'Chef Pierre',
      'email': 'cinema_owner@breadhub.com',
      'password': 'password123',
      'role': 'owner',
      'phone': '+62 812-9988-7766',
      'address': 'Jl. Palagan Tentara Pelajar No. 68, Sleman, Yogyakarta',
      'latitude': -7.7421,
      'longitude': 110.3725,
    });

    final owner3Id = await db.insert('users', {
      'name': 'Chef Kalis',
      'email': 'kalis_owner@breadhub.com',
      'password': 'password123',
      'role': 'owner',
      'phone': '+62 813-5544-3322',
      'address': 'Jl. C. Simanjuntak No. 41, Terban, Gondokusuman, Yogyakarta',
      'latitude': -7.7792,
      'longitude': 110.3751,
    });

    final owner4Id = await db.insert('users', {
      'name': 'Chef Parsley',
      'email': 'parsley_owner@breadhub.com',
      'password': 'password123',
      'role': 'owner',
      'phone': '+62 814-1122-3344',
      'address': 'Jl. LPP No. 1, Gondokusuman, Yogyakarta',
      'latitude': -7.7828,
      'longitude': 110.3912,
    });

    final viaViaId = await db.insert('bakeries', {
      'name': 'Via Via Bakery & Cafe',
      'description':
          'Famous organic sourdough, artisan European loaves, and fresh pastries baked daily in southern Yogyakarta.',
      'imageUrl':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600&auto=format&fit=crop&q=80',
      'status': 'open',
      'address': 'Jl. Prawirotaman No. 30, Mergangsan, Yogyakarta',
      'latitude': -7.8188,
      'longitude': 110.3702,
      'ownerId': owner1Id,
      'rating': 4.9,
      'deliveryTimeMinutes': '15-20 min',
    });

    final cinemaId = await db.insert('bakeries', {
      'name': 'Cinema Bakery',
      'description':
          'Authentic French patisserie in Sleman crafting hand-laminated croissants, pain au chocolat, & fruit tarts.',
      'imageUrl':
          'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=600&auto=format&fit=crop&q=80',
      'status': 'open',
      'address': 'Jl. Palagan Tentara Pelajar No. 68, Sleman, Yogyakarta',
      'latitude': -7.7421,
      'longitude': 110.3725,
      'ownerId': owner2Id,
      'rating': 4.8,
      'deliveryTimeMinutes': '20-30 min',
    });

    final kalisId = await db.insert('bakeries', {
      'name': 'Kalis Donuts & Bakery',
      'description':
          'Yogyakarta\'s iconic artisan brioche donut atelier featuring gourmet toppings & soft milk buns.',
      'imageUrl':
          'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?w=600&auto=format&fit=crop&q=80',
      'status': 'open',
      'address': 'Jl. C. Simanjuntak No. 41, Terban, Gondokusuman, Yogyakarta',
      'latitude': -7.7792,
      'longitude': 110.3751,
      'ownerId': owner3Id,
      'rating': 4.9,
      'deliveryTimeMinutes': '10-15 min',
    });

    final parsleyId = await db.insert('bakeries', {
      'name': 'Parsley Bakery & Bistro',
      'description':
          'Premium European-Indonesian bakery known for artisanal sourdough boules, savory cheese rolls, & smoked beef croissants.',
      'imageUrl':
          'https://images.unsplash.com/photo-1517433670267-08bbd4be890f?w=600&auto=format&fit=crop&q=80',
      'status': 'open',
      'address': 'Jl. LPP No. 1, Gondokusuman, Yogyakarta',
      'latitude': -7.7828,
      'longitude': 110.3912,
      'ownerId': owner4Id,
      'rating': 4.7,
      'deliveryTimeMinutes': '15-25 min',
    });

    final items = [
      {
        'name': 'Country Sourdough Boule',
        'description':
            'Our signature 48-hour fermented organic sourdough with a crispy crust & open crumb.',
        'price': 45000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=500&auto=format&fit=crop&q=80',
        'category': 'Sourdough',
        'isVegan': 1,
        'inStock': 1,
        'bakeryId': viaViaId,
      },
      {
        'name': 'Olive & Rosemary Loaf',
        'description':
            'Infused with fresh organic rosemary and studded with salt-cured Kalamata olives.',
        'price': 55000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1549931319-a545dcf3bc73?w=500&auto=format&fit=crop&q=80',
        'category': 'Sourdough',
        'isVegan': 1,
        'inStock': 1,
        'bakeryId': viaViaId,
      },
      {
        'name': 'Organic Whole Wheat Loaf',
        'description':
            'Dense, fiber-rich loaf made with 100% stone-ground Indonesian wheat.',
        'price': 42000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500&auto=format&fit=crop&q=80',
        'category': 'Sourdough',
        'isVegan': 1,
        'inStock': 1,
        'bakeryId': viaViaId,
      },
      {
        'name': 'Classic Butter Croissant',
        'description':
            'Hand-laminated with premium French cultured butter for 27 flaky, golden layers.',
        'price': 24000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=500&auto=format&fit=crop&q=80',
        'category': 'Pastries',
        'isVegan': 0,
        'inStock': 1,
        'bakeryId': cinemaId,
      },
      {
        'name': 'Pain au Chocolat',
        'description': 'Double-filled with 64% Valrhona dark chocolate batons.',
        'price': 28000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1608198093002-ad4e005484ec?w=500&auto=format&fit=crop&q=80',
        'category': 'Pastries',
        'isVegan': 0,
        'inStock': 1,
        'bakeryId': cinemaId,
      },
      {
        'name': 'Fresh Raspberry Fruit Tart',
        'description':
            'Crispy sablé pastry shell filled with vanilla bean diplomat cream & raspberries.',
        'price': 38000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1519869325930-281384150729?w=500&auto=format&fit=crop&q=80',
        'category': 'Cakes & Tarts',
        'isVegan': 0,
        'inStock': 1,
        'bakeryId': cinemaId,
      },
      {
        'name': 'Tiramisu Brioche Donut',
        'description':
            'Fluffy artisan brioche filled with espresso mascarpone cream & dusted with dark cocoa.',
        'price': 22000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?w=500&auto=format&fit=crop&q=80',
        'category': 'Donuts',
        'isVegan': 0,
        'inStock': 1,
        'bakeryId': kalisId,
      },
      {
        'name': 'Belgian Dark Chocolate Glaze',
        'description':
            'Soft glazed donut topped with melted 70% Belgian chocolate & cacao nibs.',
        'price': 20000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=500&auto=format&fit=crop&q=80',
        'category': 'Donuts',
        'isVegan': 0,
        'inStock': 1,
        'bakeryId': kalisId,
      },
      {
        'name': 'Cinnamon Sugar Ring',
        'description':
            'Classic ring donut tossed in Ceylon cinnamon and organic cane sugar.',
        'price': 18000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1530610476181-d83430b64dcd?w=500&auto=format&fit=crop&q=80',
        'category': 'Donuts',
        'isVegan': 1,
        'inStock': 1,
        'bakeryId': kalisId,
      },
      {
        'name': 'Garlic Butter Sourdough',
        'description':
            'Crusty sourdough loaf soaked in roasted garlic herb butter.',
        'price': 48000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1579697096985-41fe1430e5df?w=500&auto=format&fit=crop&q=80',
        'category': 'Sourdough',
        'isVegan': 0,
        'inStock': 1,
        'bakeryId': parsleyId,
      },
      {
        'name': 'Smoked Beef Croissant',
        'description':
            'Savory croissant stuffed with premium beef bacon, melted cheddar & Dijon mustard.',
        'price': 34000.0,
        'imageUrl':
            'https://images.unsplash.com/photo-1509722747041-616f39b57569?w=500&auto=format&fit=crop&q=80',
        'category': 'Pastries',
        'isVegan': 0,
        'inStock': 1,
        'bakeryId': parsleyId,
      },
    ];

    for (var item in items) {
      await db.insert('bakery_items', item);
    }
  }
}
