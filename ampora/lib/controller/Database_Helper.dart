import 'dart:developer';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:ampora/modal/StationModal.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ampora.db');

    log('📂 Database path: $path');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Create tables
  Future<void> _onCreate(Database db, int version) async {
    log('🔨 Creating database tables...');

    // Stations table - matches your Station model
    await db.execute('''
      CREATE TABLE stations (
        markerID TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        price TEXT,
        available INTEGER,
        type TEXT,
        chargerTypes TEXT,
        connectors TEXT,
        rating INTEGER,
        total INTEGER,
        isCharging INTEGER NOT NULL,
        isSwapping INTEGER NOT NULL,
        isSolar INTEGER NOT NULL,
        openingTime INTEGER,
        closingTime INTEGER,
        phoneNumber TEXT,
        stationImage TEXT,
        status INTEGER NOT NULL,
        adminEmail TEXT,
        batteries TEXT,
        syncedAt TEXT
      )
    ''');

    // User profile cache
    await db.execute('''
      CREATE TABLE user_profile (
        uid TEXT PRIMARY KEY,
        email TEXT,
        firstName TEXT,
        lastName TEXT,
        role TEXT,
        profileImageUrl TEXT,
        sessions INTEGER DEFAULT 0,
        swaps INTEGER DEFAULT 0,
        coins INTEGER DEFAULT 0,
        updatedAt TEXT
      )
    ''');

    // Bookings table
    await db.execute('''
      CREATE TABLE bookings (
        bookingId TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        stationId TEXT NOT NULL,
        stationName TEXT NOT NULL,
        bookingType TEXT NOT NULL,
        date TEXT NOT NULL,
        timeSlot TEXT NOT NULL,
        status TEXT NOT NULL,
        totalAmount INTEGER,
        coinsEarned INTEGER,
        createdAt TEXT,
        syncedToServer INTEGER DEFAULT 0
      )
    ''');

    // Chat messages cache
    await db.execute('''
      CREATE TABLE chat_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        messageType TEXT NOT NULL,
        messageText TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        customData TEXT
      )
    ''');

    // Search history
    await db.execute('''
      CREATE TABLE search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        searchQuery TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    log('✅ Database tables created');
  }

  // Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    log('🔄 Upgrading database from v$oldVersion to v$newVersion');

    if (oldVersion < 2) {
      await db.execute('ALTER TABLE stations ADD COLUMN syncedAt TEXT');
    }
  }

  // ==================== STATIONS ====================

  // Insert or update station
  Future<void> insertStation(Station station) async {
    final db = await database;
    await db.insert(
      'stations',
      _stationToMap(station),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Bulk insert stations (faster)
  Future<void> insertStations(List<Station> stations) async {
    final db = await database;
    final batch = db.batch();

    for (var station in stations) {
      batch.insert(
        'stations',
        _stationToMap(station),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
    log('✅ Inserted ${stations.length} stations to SQLite');
  }

  // Convert Station to Map for SQLite
  Map<String, dynamic> _stationToMap(Station station) {
    return {
      'markerID': station.markerID.value,
      'name': station.name,
      'address': station.address,
      'latitude': station.position.latitude,
      'longitude': station.position.longitude,
      'price': station.price,
      'available': station.available,
      'type': station.type,
      'chargerTypes': station.chargerTypes.join(','),
      'connectors': station.connectors.join(','),
      'rating': station.rating,
      'total': station.total,
      'isCharging': station.isCharging ? 1 : 0,
      'isSwapping': station.isSwapping ? 1 : 0,
      'isSolar': station.isSolar ? 1 : 0,
      'openingTime': station.openingTime,
      'closingTime': station.closingTime,
      'phoneNumber': station.phoneNumber,
      'stationImage': station.stationImage,
      'status': station.status ? 1 : 0,
      'adminEmail': station.adminEmail,
      'batteries': jsonEncode(station.batteries.map((b) => b.toMap()).toList()),
      'syncedAt': DateTime.now().toIso8601String(),
    };
  }

  // Get all stations from local DB
  Future<List<Map<String, dynamic>>> getStations() async {
    final db = await database;
    return await db.query(
      'stations',
      where: 'status = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );
  }

  // Search stations by name, address, or city
  Future<List<Map<String, dynamic>>> searchStations(String query) async {
    final db = await database;
    return await db.query(
      'stations',
      where: 'status = ? AND (name LIKE ? OR address LIKE ?)',
      whereArgs: [1, '%$query%', '%$query%'],
    );
  }

  // Get stations by type
  Future<List<Map<String, dynamic>>> getStationsByType({
    bool? isCharging,
    bool? isSwapping,
    bool? isSolar,
  }) async {
    final db = await database;
    String whereClause = 'status = 1';
    List<dynamic> whereArgs = [];

    if (isCharging != null) {
      whereClause += ' AND isCharging = ?';
      whereArgs.add(isCharging ? 1 : 0);
    }
    if (isSwapping != null) {
      whereClause += ' AND isSwapping = ?';
      whereArgs.add(isSwapping ? 1 : 0);
    }
    if (isSolar != null) {
      whereClause += ' AND isSolar = ?';
      whereArgs.add(isSolar ? 1 : 0);
    }

    return await db.query('stations', where: whereClause, whereArgs: whereArgs);
  }

  // Get station by markerID
  Future<Map<String, dynamic>?> getStationById(String markerID) async {
    final db = await database;
    final results = await db.query(
      'stations',
      where: 'markerID = ?',
      whereArgs: [markerID],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // Delete old stations (cleanup)
  Future<void> deleteOldStations({int daysOld = 7}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    await db.delete(
      'stations',
      where: 'syncedAt < ?',
      whereArgs: [cutoffDate.toIso8601String()],
    );
    log('🧹 Deleted stations older than $daysOld days');
  }

  // Clear all stations
  Future<void> clearAllStations() async {
    final db = await database;
    await db.delete('stations');
    log('🗑️ All stations cleared');
  }

  // ==================== USER PROFILE ====================

  // Save user profile
  Future<void> saveUserProfile(Map<String, dynamic> userData) async {
    final db = await database;
    await db.insert('user_profile', {
      'uid': userData['uid'],
      'email': userData['email'],
      'firstName': userData['first_name'],
      'lastName': userData['last_name'],
      'role': userData['role'],
      'profileImageUrl': userData['profile_image_url'] ?? '',
      'sessions': userData['sessions'] ?? 0,
      'swaps': userData['swaps'] ?? 0,
      'coins': userData['coins'] ?? 0,
      'updatedAt': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    log('✅ User profile saved to SQLite');
  }

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final db = await database;
    final results = await db.query(
      'user_profile',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // Update user stats
  Future<void> updateUserStats({
    required String uid,
    int? sessions,
    int? swaps,
    int? coins,
  }) async {
    final db = await database;
    Map<String, dynamic> updates = {
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (sessions != null) updates['sessions'] = sessions;
    if (swaps != null) updates['swaps'] = swaps;
    if (coins != null) updates['coins'] = coins;

    await db.update(
      'user_profile',
      updates,
      where: 'uid = ?',
      whereArgs: [uid],
    );
    log('✅ User stats updated in SQLite');
  }

  // ==================== BOOKINGS ====================

  // Save booking
  Future<void> saveBooking(Map<String, dynamic> booking) async {
    final db = await database;
    await db.insert('bookings', {
      'bookingId': booking['bookingId'],
      'userId': booking['userId'],
      'stationId': booking['stationId'] ?? '',
      'stationName': booking['stationName'],
      'bookingType': booking['bookingType'],
      'date': booking['date'],
      'timeSlot': booking['timeSlot'],
      'status': booking['status'],
      'totalAmount': booking['totalAmount'],
      'coinsEarned': booking['coinsEarned'],
      'createdAt': booking['createdAt'],
      'syncedToServer': booking['syncedToServer'] ?? 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    log('✅ Booking saved to SQLite');
  }

  // Get user bookings
  Future<List<Map<String, dynamic>>> getUserBookings(String userId) async {
    final db = await database;
    return await db.query(
      'bookings',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
  }

  // Get unsynced bookings
  Future<List<Map<String, dynamic>>> getUnsyncedBookings() async {
    final db = await database;
    return await db.query(
      'bookings',
      where: 'syncedToServer = ?',
      whereArgs: [0],
    );
  }

  // Mark booking as synced
  Future<void> markBookingAsSynced(String bookingId) async {
    final db = await database;
    await db.update(
      'bookings',
      {'syncedToServer': 1},
      where: 'bookingId = ?',
      whereArgs: [bookingId],
    );
  }

  // ==================== CHAT MESSAGES ====================

  // Save chat message
  Future<void> saveChatMessage({
    required String userId,
    required String messageType,
    required String messageText,
    String? customData,
  }) async {
    final db = await database;
    await db.insert('chat_messages', {
      'userId': userId,
      'messageType': messageType,
      'messageText': messageText,
      'timestamp': DateTime.now().toIso8601String(),
      'customData': customData,
    });
  }

  // Get chat history
  Future<List<Map<String, dynamic>>> getChatHistory(
    String userId, {
    int limit = 50,
  }) async {
    final db = await database;
    return await db.query(
      'chat_messages',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
  }

  // Clear chat history
  Future<void> clearChatHistory(String userId) async {
    final db = await database;
    await db.delete('chat_messages', where: 'userId = ?', whereArgs: [userId]);
    log('🗑️ Chat history cleared for user $userId');
  }

  // ==================== SEARCH HISTORY ====================

  // Save search query
  Future<void> saveSearchQuery(String userId, String query) async {
    final db = await database;
    await db.insert('search_history', {
      'userId': userId,
      'searchQuery': query,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // Get search history
  Future<List<Map<String, dynamic>>> getSearchHistory(
    String userId, {
    int limit = 10,
  }) async {
    final db = await database;
    return await db.query(
      'search_history',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
  }

  // Clear search history
  Future<void> clearSearchHistory(String userId) async {
    final db = await database;
    await db.delete('search_history', where: 'userId = ?', whereArgs: [userId]);
    log('🗑️ Search history cleared for user $userId');
  }

  // ==================== UTILITY ====================

  // Clear all data
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('stations');
    await db.delete('user_profile');
    await db.delete('bookings');
    await db.delete('chat_messages');
    await db.delete('search_history');
    log('🗑️ All local data cleared');
  }

  // Get database stats
  Future<Map<String, int>> getDatabaseStats() async {
    final db = await database;

    final stationCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM stations'),
        ) ??
        0;

    final bookingCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM bookings'),
        ) ??
        0;

    final chatCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM chat_messages'),
        ) ??
        0;

    return {
      'stations': stationCount,
      'bookings': bookingCount,
      'messages': chatCount,
    };
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
