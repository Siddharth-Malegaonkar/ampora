import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ampora/controller/GeminiAI_Services.dart';
import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/controller/Database_Helper.dart';
import 'package:ampora/view/ChargingStations_Screen.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  List<Map<String, dynamic>> messages = [];

  List<Map<String, dynamic>> quickReplies = [
    {'text': 'Nearby Stations', 'icon': '📍'},
    {'text': 'Book Charging', 'icon': '🔋'},
    {'text': 'Book Battery Swap', 'icon': '🔄'},
    {'text': 'My Bookings', 'icon': '📋'},
  ];

  TextEditingController inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  GeminiService _geminiService = GeminiService();
  UserController _userController = UserController();
  StationController _stationController = StationController();
  DatabaseHelper _dbHelper = DatabaseHelper();

  Map<String, dynamic>? _pendingBooking;
  bool _isLoading = false;
  bool _chatHistoryLoaded = false;

  @override
  void initState() {
    super.initState();
    _initializeChatbot();
  }

  Future<void> _initializeChatbot() async {
    await _loadUserData();
    await _loadChatHistory();

    // Only show welcome message if no chat history
    if (messages.isEmpty) {
      _addBotMessage(
        "Hey! I'm your AMPORA Assistant 🤖\n\n"
        "I can help you:\n"
        "• Find nearby charging stations 📍\n"
        "• Book charging or battery swap 🔋\n"
        "• Check your bookings 📋\n"
        "• Answer EV questions 💡\n\n"
        "What would you like to do?",
        saveToDb: true,
      );
    }
  }

  Future<void> _loadUserData() async {
    await _userController.getSharedPrefData();
    await _stationController.loadStationsFromFirebase();
  }

  // Load chat history from SQLite
  Future<void> _loadChatHistory() async {
    if (_userController.uid.isEmpty) return;

    try {
      final history = await _dbHelper.getChatHistory(
        _userController.uid,
        limit: 50,
      );

      if (history.isNotEmpty) {
        setState(() {
          messages =
              history.reversed.map((msg) {
                return {
                  'type': msg['messageType'],
                  'text': msg['messageText'],
                  'time': _formatTimestamp(msg['timestamp']),
                  'customWidget': null, // Custom widgets not persisted
                };
              }).toList();
          _chatHistoryLoaded = true;
        });

        _scrollToBottom();
        log("✅ Loaded ${messages.length} chat messages from history");
      }
    } catch (e) {
      log("❌ Error loading chat history: $e");
    }
  }

  String _formatTimestamp(String isoString) {
    try {
      final dateTime = DateTime.parse(isoString);
      final hour =
          dateTime.hour > 12
              ? dateTime.hour - 12
              : (dateTime.hour == 0 ? 12 : dateTime.hour);
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      return "${hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} $period";
    } catch (e) {
      return isoString;
    }
  }

  void _addBotMessage(
    String text, {
    Widget? customWidget,
    bool saveToDb = true,
  }) {
    setState(() {
      messages.add({
        'type': 'bot',
        'text': text,
        'time': _getTime(),
        'customWidget': customWidget,
      });
    });

    // Save to database
    if (saveToDb && _userController.uid.isNotEmpty) {
      _dbHelper.saveChatMessage(
        userId: _userController.uid,
        messageType: 'bot',
        messageText: text,
      );
    }

    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    setState(() {
      messages.add({'type': 'user', 'text': text, 'time': _getTime()});
    });

    // Save to database
    if (_userController.uid.isNotEmpty) {
      _dbHelper.saveChatMessage(
        userId: _userController.uid,
        messageType: 'user',
        messageText: text,
      );
    }

    _scrollToBottom();
  }

  String _getTime() {
    final now = TimeOfDay.now();
    return "${now.hourOfPeriod.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}";
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Clear chat history
  Future<void> _clearChatHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFF1A1A1F),
            title: Text(
              'Clear Chat History?',
              style: TextStyle(color: Colors.white),
            ),
            content: Text(
              'This will delete all your chat messages.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel', style: TextStyle(color: Colors.white70)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Clear', style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
    );

    if (confirm == true) {
      await _dbHelper.clearChatHistory(_userController.uid);
      setState(() {
        messages.clear();
      });
      _addBotMessage(
        "Chat history cleared! How can I help you today?",
        saveToDb: true,
      );
      log("🗑️ Chat history cleared");
    }
  }

  void sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _addUserMessage(text);
    inputController.clear();

    setState(() => _isLoading = true);

    try {
      final response = await _geminiService.sendMessage(text, {
        'userId': _userController.uid,
        'userName': '${_userController.firstName} ${_userController.lastName}',
        'userEmail': _userController.email,
        'coins': _userController.coins,
        'sessions': _userController.sessions,
        'swaps': _userController.swaps,
      });

      setState(() => _isLoading = false);

      // Handle nearby stations request
      if (response['isNearbyRequest'] == true) {
        _showNearbyStations();
        return;
      }

      // Handle booking request
      if (response['isBookingRequest'] == true) {
        _handleBookingFlow(response);
        return;
      }

      // Normal message
      _addBotMessage(response['message']);
    } catch (e) {
      setState(() => _isLoading = false);
      log("Error: $e");
      _addBotMessage("Sorry, I couldn't process that. Please try again.");
    }
  }

  void _showNearbyStations() {
    final nearbyStations = _stationController.allStations.take(5).toList();

    if (nearbyStations.isEmpty) {
      _addBotMessage("Sorry, I couldn't find any nearby stations.");
      return;
    }

    final stationsWidget = Column(
      children: [
        ...nearbyStations.map((station) {
          return Container(
            margin: EdgeInsets.only(bottom: 8),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color(0xFF0C0C0E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.ev_station, color: Color(0xFF9B5DE5), size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        station.address,
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
              ],
            ),
          );
        }).toList(),
        SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChargingStationsScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF9B5DE5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'View All Stations',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );

    _addBotMessage(
      "Here are ${nearbyStations.length} charging stations near you:",
      customWidget: stationsWidget,
      saveToDb: false, // Don't save custom widgets
    );
  }

  void _handleBookingFlow(Map<String, dynamic> response) {
    final bookingType = response['bookingType'];
    final extractedInfo = response['extractedInfo'];
    final needsMoreInfo = response['needsMoreInfo'] as List;

    if (needsMoreInfo.isEmpty) {
      _showBookingConfirmation(bookingType, extractedInfo);
    } else {
      _addBotMessage(response['message']);
      _pendingBooking = {'type': bookingType, 'info': extractedInfo};
    }
  }
  // void _handleBookingFlow(Map<String, dynamic> response) {
  //   final bookingType = response['bookingType'];
  //   final extractedInfo = response['extractedInfo'];
  //   final needsMoreInfo = response['needsMoreInfo'] as List;

  //   // New required booking fields
  //   final requiredFields = ['stationName', 'date', 'timeSlot'];
  //   if (bookingType == 'charging') {
  //     requiredFields.addAll([
  //       'chargingType',
  //       'connectorType',
  //       'estimatedCharge',
  //     ]);
  //   }

  //   // Detect missing info dynamically
  //   final missingInfo =
  //       requiredFields
  //           .where(
  //             (field) =>
  //                 extractedInfo[field] == null ||
  //                 extractedInfo[field].toString().trim().isEmpty,
  //           )
  //           .toList();

  //   if (missingInfo.isEmpty) {
  //     _showBookingConfirmation(bookingType, extractedInfo);
  //   } else {
  //     _addBotMessage(
  //       "I still need your ${missingInfo.join(', ')} to complete the booking.",
  //     );
  //     _pendingBooking = {'type': bookingType, 'info': extractedInfo};
  //   }
  // }

  void _showBookingConfirmation(String bookingType, Map<String, dynamic> info) {
    final station = _stationController.allStations.firstWhere(
      (s) => s.name.toLowerCase().contains(
        info['stationName']?.toLowerCase() ?? '',
      ),
      orElse: () => _stationController.allStations.first,
    );

    final confirmationWidget = Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF0C0C0E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFF9B5DE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                bookingType == 'charging'
                    ? Icons.ev_station
                    : Icons.battery_charging_full,
                color: Color(0xFF9B5DE5),
              ),
              SizedBox(width: 8),
              Text(
                bookingType == 'charging'
                    ? 'Charging Booking'
                    : 'Battery Swap Booking',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _buildInfoRow('Station', station.name),
          _buildInfoRow('Date', info['date'] ?? 'Today'),
          _buildInfoRow('Time', info['timeSlot'] ?? '10:00 AM'),
          //_buildInfoRow('Charging Type', info['chargingType'] ?? '--'),
          //_buildInfoRow('Connector Type', info['connector'] ?? '--'),
          _buildInfoRow('Estimated Charge', info['estimatedCharge'] ?? '--'),

          if (bookingType == 'battery_swap')
            _buildInfoRow('Vehicle', info['vehicleModel'] ?? '--'),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _confirmBooking(bookingType, info, station),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF9B5DE5),
                  ),
                  child: Text(
                    '✅ Confirm',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _addBotMessage('Booking cancelled. How else can I help?');
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Color(0xFF9B5DE5)),
                  ),
                  child: Text(
                    '❌ Cancel',
                    style: TextStyle(color: Color(0xFF9B5DE5)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    _addBotMessage(
      'Here are your booking details:',
      customWidget: confirmationWidget,
      saveToDb: false, // Don't save widgets to DB
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white70)),
          Text(
            value,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmBooking(
    String bookingType,
    Map<String, dynamic> info,
    dynamic station,
  ) async {
    setState(() => _isLoading = true);

    try {
      final result = await _geminiService.sendBookingToN8N(
        bookingType: bookingType,
        userId: _userController.uid,
        userName: '${_userController.firstName} ${_userController.lastName}',
        userEmail: _userController.email,
        stationName: station.name,
        stationAddress: station.address,
        date: info['date'] ?? 'Today',
        timeSlot: info['timeSlot'] ?? '10:00 AM',
        //chargingType: info['chargingType'] ?? 'Fast',
        // connector: info['connector'] ?? 'CCS2',
        //estimatedCharge: info['estimatedCharge'] ?? 5,
        vehicleModel: info['vehicleModel'] ?? 'EV',
        batteryType:
            bookingType == 'battery_swap' ? info['vehicleModel'] : null,
        estimatedTime: bookingType == 'battery_swap' ? 15 : null,

        paymentMethod: 'upi',
        totalAmount: 0,
        coinsEarned: 25,
        walletDeducted: 0,
        sessions:
            bookingType == 'charging'
                ? _userController.sessions + 1
                : _userController.sessions,
        swaps:
            bookingType == 'battery_swap'
                ? _userController.swaps + 1
                : _userController.swaps,
        coins: _userController.coins + 25,
      );

      setState(() => _isLoading = false);

      if (result['success']) {
        // Save booking to local DB for offline access
        await _dbHelper.saveBooking({
          'bookingId': result['bookingId'],
          'userId': _userController.uid,
          'stationId': station.markerID.value,
          'stationName': station.name,
          'bookingType': bookingType,
          'date': info['date'] ?? 'Today',
          'timeSlot': info['timeSlot'] ?? '10:00 AM',
          'status': 'confirmed',
          'totalAmount': 500,
          'coinsEarned': 25,
          'createdAt': DateTime.now().toUtc().toIso8601String(),
          'syncedToServer': 1,
        });

        _addBotMessage(
          '🎉 Booking confirmed!\n\n'
          '📋 Booking ID: ${result['bookingId']}\n'
          '💰 You earned 25 coins!\n\n'
          'Check your bookings in the app.',
        );
      } else {
        _addBotMessage(
          '❌ Booking failed: ${result['error']}\n\nPlease try again.',
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _addBotMessage('Error creating booking. Please try again.');
    }
  }

  // Future<void> _confirmBooking(
  //   String bookingType,
  //   Map<String, dynamic> info,
  //   dynamic station,
  // ) async {
  //   setState(() => _isLoading = true);

  //   try {
  //     // ✅ Fetch pricePerKwh from Firestore
  //     final docSnapshot =
  //         await FirebaseFirestore.instance
  //             .collection('stations')
  //             .doc(station.markerID.value)
  //             .get();

  //     int price = 0;
  //     if (docSnapshot.exists && docSnapshot.data() != null) {
  //       price = (docSnapshot.data()!['price'] ?? 0).toDouble();
  //     }

  //     // ✅ Calculate totalAmount
  //     int estimatedCharge =
  //         int.tryParse(info['estimatedCharge']?.toString() ?? '0') ?? 0;
  //     int totalAmount = estimatedCharge * price;

  //     log('💰 Station price per kWh: $price');
  //     log('🔋 Estimated charge: $estimatedCharge');
  //     log('💸 Total amount: $totalAmount');

  //     // ✅ Send data to webhook (n8n)
  //     final result = await _geminiService.sendBookingToN8N(
  //       bookingType: bookingType,
  //       userId: _userController.uid,
  //       userName: '${_userController.firstName} ${_userController.lastName}',
  //       userEmail: _userController.email,
  //       stationName: station.name,
  //       stationAddress: station.address,
  //       date: info['date'] ?? 'Today',
  //       timeSlot: info['timeSlot'] ?? '10:00 AM',
  //       chargingType: info['chargingType'] ?? 'Fast',
  //       connector: info['connector'] ?? 'CCS2',
  //       estimatedCharge: info['estimatedCharge'],
  //       vehicleModel: info['vehicleModel'] ?? 'EV',
  //       batteryType:
  //           bookingType == 'battery_swap' ? info['vehicleModel'] : null,
  //       estimatedTime: bookingType == 'battery_swap' ? 15 : null,
  //       paymentMethod: 'upi',
  //       totalAmount: totalAmount, // ✅ Dynamic total now
  //       coinsEarned: 25,
  //       walletDeducted: 0,
  //       sessions:
  //           bookingType == 'charging'
  //               ? _userController.sessions + 1
  //               : _userController.sessions,
  //       swaps:
  //           bookingType == 'battery_swap'
  //               ? _userController.swaps + 1
  //               : _userController.swaps,
  //       coins: _userController.coins + 25,
  //     );

  //     setState(() => _isLoading = false);

  //     if (result['success']) {
  //       await _dbHelper.saveBooking({
  //         'bookingId': result['bookingId'],
  //         'userId': _userController.uid,
  //         'stationId': station.markerID.value,
  //         'stationName': station.name,
  //         'bookingType': bookingType,
  //         'date': info['date'] ?? 'Today',
  //         'timeSlot': info['timeSlot'] ?? '10:00 AM',
  //         'status': 'confirmed',
  //         'totalAmount': totalAmount,
  //         'coinsEarned': 25,
  //         'createdAt': DateTime.now().toUtc().toIso8601String(),
  //         'syncedToServer': 1,
  //       });

  //       _addBotMessage(
  //         '🎉 Booking confirmed!\n\n'
  //         '📋 Booking ID: ${result['bookingId']}\n'
  //         '💰 Estimated: ₹${totalAmount.toStringAsFixed(2)}\n'
  //         '💎 You earned 25 coins!\n\n'
  //         'Check your bookings in the app.',
  //       );
  //     } else {
  //       _addBotMessage('❌ Booking failed: ${result['error']}');
  //     }
  //   } catch (e) {
  //     setState(() => _isLoading = false);
  //     log("❌ Booking error: $e");
  //     _addBotMessage('Error creating booking. Please try again.');
  //   }
  // }

  @override
  void dispose() {
    inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0C0C0E),
      body: SafeArea(
        child: Column(
          children: [
            // Header with Clear Chat option
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A1A1F), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/images/logoimg.png"),
                        fit: BoxFit.contain,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromARGB(
                            255,
                            242,
                            175,
                            255,
                          ).withOpacity(0.2),
                          blurRadius: 12,
                          spreadRadius: 2,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AMPORA Assistant',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          '● Online',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Clear chat button
                  IconButton(
                    onPressed: _clearChatHistory,
                    icon: Icon(Icons.delete_outline, color: Colors.white54),
                    tooltip: 'Clear Chat',
                  ),
                ],
              ),
            ),

            // Messages
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isLoading && index == messages.length) {
                    return Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          margin: EdgeInsets.all(8),
                          child: Image.asset("assets/images/logoimg.png"),
                        ),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(0xFF1A1A1F),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF9B5DE5),
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Thinking...',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  final msg = messages[index];
                  if (msg['type'] == 'bot') {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage("assets/images/logoimg.png"),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                margin: EdgeInsets.symmetric(vertical: 6),
                                decoration: BoxDecoration(
                                  color: Color(0xFF1A1A1F),
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                  ),
                                  border: Border.all(
                                    color: Color(0xFF9B5DE5).withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg['text'],
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      msg['time'],
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (msg['customWidget'] != null)
                                Padding(
                                  padding: EdgeInsets.only(top: 8),
                                  child: msg['customWidget'],
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Container(
                            padding: EdgeInsets.all(12),
                            margin: EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  msg['text'],
                                  style: TextStyle(color: Colors.white),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  msg['time'],
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
            ),

            // Quick Replies
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                itemCount: quickReplies.length,
                itemBuilder: (context, index) {
                  final reply = quickReplies[index];
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => sendMessage(reply['text']),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF1A1A1F),
                          border: Border.all(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${reply['icon']} ${reply['text']}",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Input Area
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: Color(0xFF1A1A1F),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5),
                            width: 1.5,
                          ),
                        ),
                      ),
                      onSubmitted: sendMessage,
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => sendMessage(inputController.text),
                    child: Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
