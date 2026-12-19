import 'dart:developer';

import 'package:ampora/controller/User_Controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ampora/local_secrets.dart';

class GeminiService {
  final String apiKey = geminiApiKey;
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash-lite',
      apiKey: apiKey,
      generationConfig: GenerationConfig(temperature: 0.7, topP: 0.9),
    );
  }

  Future<Map<String, dynamic>> sendMessage(
    String userPrompt,
    Map<String, dynamic> userData,
  ) async {
    try {
      final lower = userPrompt.toLowerCase();

      // 👋 Handle greetings FIRST
      if (lower.contains("hey") ||
          lower.contains("hi") ||
          lower.contains("hello") ||
          lower.contains("hii")) {
        return {
          'message':
              "Hey there 👋 I'm Ampora Assistant! Ready to help you find a charging station or make a booking.",
        };
      }

      // 📍 Nearby request detection
      if (lower.contains("nearby") ||
          lower.contains("closest") ||
          lower.contains("stations near") ||
          lower.contains("find stations") ||
          lower.contains("show stations")) {
        return {
          'isNearbyRequest': true,
          'message': "Got it — showing nearby EV stations for you ⚡",
        };
      }

      // 🔋 Booking request detection
      if (lower.contains("book") ||
          lower.contains("reserve") ||
          lower.contains("slot") ||
          lower.contains("charging") ||
          lower.contains("charge point") ||
          lower.contains("swap battery") ||
          lower.contains("battery swap")) {
        // Determine booking type
        String bookingType = 'charging';
        if (lower.contains("swap") || lower.contains("battery swap")) {
          bookingType = 'battery_swap';
        }

        // Use Gemini to extract booking details
        return await _extractBookingDetails(userPrompt, bookingType);
      }

      // Normal conversation - call Gemini
      const amporaContext = '''
You are Ampora Assistant — the official AI chatbot for the Ampora EV Charging App.

Your expertise covers:

🚗 **EV Vehicles & Brands**
- All electric vehicle manufacturers (Tesla, BYD, Tata, MG, Hyundai, Mahindra, Ather, Ola, etc.)
- Vehicle specifications, range, battery capacity, charging speeds
- Comparisons between EV models
- Upcoming EV launches and market trends

🔌 **Charging Connectors & Standards**
- Type 1 (SAE J1772) - Common in North America, Japan
- Type 2 (Mennekes/IEC 62196) - European standard, most common globally
- CCS1 & CCS2 (Combined Charging System) - Fast DC charging
- CHAdeMO - Japanese fast charging standard
- GB/T - Chinese standard
- Tesla Supercharger & proprietary connectors
- Bharat DC-001 & AC-001 - Indian standards
- Help users identify which connector their vehicle uses

⚡ **Charging Types & Speeds**
- AC Slow (3.3 kW) - 6-8 hours full charge
- AC Fast (7.4 kW - 22 kW) - 3-4 hours
- DC Fast (50 kW - 150 kW) - 30-60 minutes to 80%
- DC Ultra-Fast (150 kW+) - 15-30 minutes to 80%
- Home charging vs public charging
- Charging costs and time estimates

🔋 **Battery Technology**
- Lithium-ion, LFP, NMC, NCA battery types
- Battery degradation and health tips
- Range anxiety solutions
- Battery warranty information
- Thermal management

💡 **EV Maintenance & Tips**
- Cost savings vs petrol/diesel
- Government incentives and subsidies (FAME scheme in India)
- Environmental benefits
- Common myths debunked
- Winter/summer charging tips
- Regenerative braking explained

📱 **Ampora Platform Features**
- Find nearby charging stations
- Book charging slots or battery swaps
- Real-time station availability
- Pricing and payment options
- Earn rewards/coins for charging

**Conversation Style:**
- Keep responses concise (2-4 sentences for simple queries, longer for technical explanations)
- Use emojis sparingly to highlight key points
- Be friendly, enthusiastic about EVs, and encouraging
- If user asks about booking/stations, guide them to those features
- For vehicle-specific connector questions, ask for their EV model if not mentioned
- Provide practical, actionable advice

**Important:** 
- Always stay on-topic about EVs, charging, and Ampora features
- If asked about non-EV topics, politely redirect to EV-related help
- For urgent issues (charging failures, payment problems), suggest contacting support
''';

      final content = [
        Content.text(amporaContext),
        Content.text("User Info: ${jsonEncode(userData)}"),
        Content.text(userPrompt),
      ];

      final response = await _model.generateContent(content);
      final text = response.text?.trim();

      if (text == null || text.isEmpty) {
        return {'message': "Hmm, I didn't get that. Could you try again?"};
      }

      return {'message': text};
    } catch (e, s) {
      print('⚠️ Gemini Error: $e\n$s');
      return {'message': "Something went wrong — please try again."};
    }
  }

  Future<Map<String, dynamic>> _extractBookingDetails(
    String userPrompt,
    String bookingType,
  ) async {
    try {
      final extractionPrompt = '''
Extract booking information from this user message: "$userPrompt"

Return ONLY valid JSON in this exact format:
{
  "stationName": "extracted station name or null",
  "date": "Today/Tomorrow or null",
  "timeSlot": "extracted time in 12h format (e.g., 2:00 PM) or null",
  "vehicleModel": "extracted vehicle model or null",
  "chargingType": "AC Fast/DC Fast/AC Slow or null",
  "connector": "Type 1/Type 2/CCS1/CCS2/CHAdeMO or null",
  "estimatedCharge": number of kWh or null
}

Rules:
- Extract station name if mentioned (e.g., "ola", "green hub", "power station")
- Convert times like "4pm", "2 pm", "10am" to "4:00 PM", "2:00 PM", "10:00 AM"
- Use "Today" or "Tomorrow" if mentioned, otherwise null
- For chargingType: identify from context ("fast charging" = "DC Fast", "slow" = "AC Slow", "ac" = "AC Fast")
- For connector: extract Type 1, Type 2, CCS1, CCS2, CHAdeMO, or null
- For estimatedCharge: extract number followed by kWh/kwh/units (e.g., "10 kWh" → 10, "5 units" → 5)
- Return null for any missing information
- Return ONLY the JSON, no other text

Example inputs:
"Book ola station today 4pm for 10 kWh fast charging" → {"stationName":"ola station","date":"Today","timeSlot":"4:00 PM","vehicleModel":null,"chargingType":"DC Fast","connector":null,"estimatedCharge":10}
"Reserve Type 2 connector tomorrow 10am for 15 units" → {"stationName":null,"date":"Tomorrow","timeSlot":"10:00 AM","vehicleModel":null,"chargingType":null,"connector":"Type 2","estimatedCharge":15}
"Book charging at green hub 5 kWh" → {"stationName":"green hub","date":null,"timeSlot":null,"vehicleModel":null,"chargingType":null,"connector":null,"estimatedCharge":5}
''';

      final response = await _model.generateContent([
        Content.text(extractionPrompt),
      ]);
      final text = response.text?.trim() ?? '';

      print('🔍 Gemini extraction response: $text');

      // Clean up response - remove markdown code blocks if present
      String cleanJson =
          text.replaceAll('```json', '').replaceAll('```', '').trim();

      Map<String, dynamic> extractedInfo;
      try {
        extractedInfo = jsonDecode(cleanJson);
      } catch (e) {
        print('⚠️ JSON parse error: $e');
        // Fallback to empty extraction
        extractedInfo = {
          'stationName': null,
          'date': null,
          'timeSlot': null,
          'vehicleModel': null,
          'chargingType': null,
          'connector': null,
          'estimatedCharge': null,
        };
      }

      // Determine what information is missing
      List<String> needsMoreInfo = [];
      if (extractedInfo['stationName'] == null)
        needsMoreInfo.add('station name');
      if (extractedInfo['date'] == null) needsMoreInfo.add('date');
      if (extractedInfo['timeSlot'] == null) needsMoreInfo.add('time slot');
      if (bookingType == 'charging') {
        if (extractedInfo['chargingType'] == null)
          needsMoreInfo.add('charging type (AC/DC)');
        if (extractedInfo['connector'] == null)
          needsMoreInfo.add('connector type');
        if (extractedInfo['estimatedCharge'] == null)
          needsMoreInfo.add('estimated charge (kWh)');
      }
      if (bookingType == 'battery_swap' &&
          extractedInfo['vehicleModel'] == null) {
        needsMoreInfo.add('vehicle model');
      }

      // Generate appropriate response message
      String message;
      if (needsMoreInfo.isEmpty) {
        // All info collected - ready to confirm
        message =
            "Perfect! I've got all the details. Let me prepare your booking...";
      } else if (needsMoreInfo.length >= 4) {
        // Missing most info - show template
        message =
            bookingType == 'charging'
                ? "Great! Let me help you book a charging station 🔋\n\n"
                    "I need:\n"
                    "• Station name\n"
                    "• Date & time\n"
                    "• Charging type (AC Fast/DC Fast)\n"
                    "• Connector (Type 1/Type 2/CCS2)\n"
                    "• How much charge? (in kWh)\n\n"
                    "Example: 'Book Green Hub today 2 PM, DC Fast, CCS2, 15 kWh'"
                : "Perfect! Let me help you book a battery swap 🔄\n\n"
                    "I need:\n"
                    "• Station name\n"
                    "• Your vehicle model\n"
                    "• Date & time\n\n"
                    "Example: 'Swap battery for Ola S1 at PowerHub today 3 PM'";
      } else {
        // Partially filled - ask for missing info
        String missing = needsMoreInfo.join(', ');
        List<String> collected = [];

        if (extractedInfo['stationName'] != null) {
          collected.add('Station: ${extractedInfo['stationName']}');
        }
        if (extractedInfo['date'] != null) {
          collected.add('Date: ${extractedInfo['date']}');
        }
        if (extractedInfo['timeSlot'] != null) {
          collected.add('Time: ${extractedInfo['timeSlot']}');
        }
        if (extractedInfo['chargingType'] != null) {
          collected.add('Charging: ${extractedInfo['chargingType']}');
        }
        if (extractedInfo['connector'] != null) {
          collected.add('Connector: ${extractedInfo['connector']}');
        }
        if (extractedInfo['estimatedCharge'] != null) {
          collected.add('Charge: ${extractedInfo['estimatedCharge']} kWh');
        }
        if (extractedInfo['vehicleModel'] != null) {
          collected.add('Vehicle: ${extractedInfo['vehicleModel']}');
        }

        String collectedStr =
            collected.isEmpty ? '' : '\n\n✅ Got: ${collected.join(', ')}';
        message = "Almost there!$collectedStr\n\n❓ I still need: $missing";
      }

      return {
        'isBookingRequest': true,
        'bookingType': bookingType,
        'extractedInfo': extractedInfo,
        'needsMoreInfo': needsMoreInfo,
        'message': message,
      };
    } catch (e, s) {
      print('⚠️ Extraction Error: $e\n$s');
      return {
        'isBookingRequest': true,
        'bookingType': bookingType,
        'extractedInfo': {
          'stationName': null,
          'date': null,
          'timeSlot': null,
          'vehicleModel': null,
          'chargingType': null,
          'connector': null,
          'estimatedCharge': null,
        },
        'needsMoreInfo': [
          'station name',
          'date',
          'time slot',
          'charging type',
          'connector',
          'estimated charge',
        ],
        'message':
            "Let's book your ${bookingType == 'charging' ? 'charging' : 'battery swap'} slot! Please provide all details.",
      };
    }
  }

  /// Sends booking to n8n webhook
  Future<Map<String, dynamic>> sendBookingToN8N({
    required String bookingType,
    required String chargingType,
    required String connector,
    required int estimatedCharge,
    required String userId,
    required String userName,
    required String userEmail,
    required String stationName,
    required String stationAddress,
    required String date,
    required String timeSlot,
    required String paymentMethod,
    required int totalAmount,
    required int coinsEarned,
    required int walletDeducted,
    required int sessions,
    required int swaps,
    required int coins,
    String? vehicleModel,
    String? batteryType,
    int? estimatedTime,
  }) async {
    final bookingId = DateTime.now().millisecondsSinceEpoch.toString();

    final bookingData = {
      "bookingId": bookingId,
      "bookingType": bookingType,
      "chargingType": chargingType,
      "coinsEarned": coinsEarned,
      "connector": connector,
      "createdAt": DateTime.now().toUtc().toIso8601String(),
      "date": date,
      "estimatedCharge": estimatedCharge,
      "paymentMethod": paymentMethod,
      "stationAddress": stationAddress,
      "stationName": stationName,
      "status": "pending",
      "timeSlot": timeSlot,
      "totalAmount": totalAmount,
      "userEmail": userEmail,
      "userId": userId,
      "userName": userName,
      "walletDeducted": walletDeducted,
      "vehicleModel": vehicleModel ?? "EV",
      "batteryType": batteryType,
      "estimatedTime": estimatedTime,
      "sessions": sessions,
      "swaps": swaps,
      "coins": coins,
    };

    try {
      log('📤 Sending booking to n8n: $bookingData');

      final res = await http.post(
        Uri.parse("https://siddharth7.app.n8n.cloud/webhook/ampora_booking"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bookingData),
      );

      log(' n8n Response: ${res.statusCode}');

      if (res.statusCode == 200) {
        log(' Booking sent successfully: ${res.body}');
        return {"success": true, "bookingId": bookingId};
      } else {
        log(' Failed to send booking: ${res.statusCode} -> ${res.body}');
        return {"success": false, "error": res.body};
      }
    } catch (e) {
      log(' Error sending to n8n: $e');
      return {"success": false, "error": e.toString()};
    }
  }
}
