import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/modal/BatteryModal.dart';
import 'package:ampora/view/BookingConfirmation_Screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BookingBatteryScreen extends StatefulWidget {
  final Station station;
  final StationController controller;

  const BookingBatteryScreen({
    super.key,
    required this.station,
    required this.controller,
  });

  @override
  State<BookingBatteryScreen> createState() => _BookingBatteryScreenState();
}

class _BookingBatteryScreenState extends State<BookingBatteryScreen> {
  String? selectedVehicle;
  Battery? selectedBattery;
  String paymentMethod = "upi";
  bool showConfirmation = false;

  String selectedDate = "Today";
  String? selectedSlot;
  int coins = 0;
  UserController userController = UserController();

  @override
  void initState() {
    super.initState();

    getData();
  }

  getData() async {
    await userController.getSharedPrefData();
    setState(() {
      coins = userController.coins;
    });
  }

  final List<String> dates = ["Today", "Tomorrow", "Oct 08", "Oct 09"];
  final List<Map<String, dynamic>> timeSlots = [
    {"time": "09:00 AM", "available": true},
    {"time": "10:00 AM", "available": true},
    {"time": "11:00 AM", "available": false},
    {"time": "12:00 PM", "available": true},
    {"time": "01:00 PM", "available": true},
    {"time": "02:00 PM", "available": true},
    {"time": "03:00 PM", "available": false},
    {"time": "04:00 PM", "available": true},
    {"time": "05:00 PM", "available": true},
    {"time": "06:00 PM", "available": true},
    {"time": "07:00 PM", "available": false},
    {"time": "08:00 PM", "available": true},
  ];

  List<Battery> get availableBatteries =>
      widget.controller.getAvailableBatteries(widget.station);

  double get selectedPrice => selectedBattery?.swapPrice ?? 0;

  void handleConfirmBooking() async {
    // Validate selections
    if (selectedBattery == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a battery pack"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a time slot"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show payment confirmation dialog
    bool? confirmPayment = await showDialog<bool>(
      context: context,
      builder: (context) => _buildPaymentConfirmationDialog(),
    );

    if (confirmPayment != true) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => const Center(
            child: CircularProgressIndicator(color: Color(0xFF9B5DE5)),
          ),
    );

    try {
      // Get user data from SharedPreferences
      UserController userController = UserController();
      await userController.getSharedPrefData();

      final bookingId = DateTime.now().millisecondsSinceEpoch.toString();
      final finalTotal = selectedPrice.toInt();

      // Bonus coins: 5% of total
      final coinsEarned = (finalTotal * 0.05).floor();

      // Deduct from wallet if selected
      int walletDeducted = 0;
      if (paymentMethod == "wallet") {
        walletDeducted = finalTotal;
        if (userController.coins < walletDeducted) {
          // Not enough balance
          Navigator.pop(context); // close loading
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Insufficient wallet balance!"),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      // Prepare booking data
      Map<String, dynamic> bookingData = {
        'bookingId': bookingId,
        'userId': userController.uid,
        'userName': '${userController.firstName} ${userController.lastName}',
        'userEmail': userController.email,
        //'phone': userController.?? '',
        'stationName': widget.station.name,
        'stationAddress': widget.station.address,
        'date': selectedDate,
        'timeSlot': selectedSlot,
        'vehicleModel': selectedVehicle,
        'batteryType': selectedBattery!.vehicleName,
        'estimatedTime': selectedBattery!.estimatedTime,
        'paymentMethod': paymentMethod,
        'totalAmount': finalTotal,
        'coinsEarned': coinsEarned,
        'walletDeducted': walletDeducted,
        'status': "pending",
        'bookingType': 'swapping', // ✅ Changed to 'swapping'
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Save booking to Firestore
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(bookingId)
          .set(bookingData);

      // Update user's swaps and coins
      Map<String, dynamic> updateData = {
        'swaps': FieldValue.increment(
          1,
        ), // ✅ Increment swaps instead of sessions
        'coins': FieldValue.increment(coinsEarned - walletDeducted),
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userController.uid)
          .update(updateData);

      // Update local SharedPreferences
      await userController.setSharedPrefData({
        'uid': userController.uid,
        'first_name': userController.firstName,
        'last_name': userController.lastName,
        'email': userController.email,
        'role': userController.role,
        'loginFlag': true,
        'sessions': userController.sessions,
        'swaps': userController.swaps + 1, // ✅ Increment swaps
        'coins': userController.coins + coinsEarned - walletDeducted,
      });

      // Close loading dialog
      Navigator.pop(context);

      // Navigate to booking confirmation screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => BookingConfirmationScreen(
                coinsEarned: coinsEarned,
                bookingId: bookingId,
              ),
        ),
      );
    } catch (e) {
      // Close loading dialog
      Navigator.pop(context);

      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Booking failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPaymentConfirmationDialog() {
    final finalTotal = selectedPrice.toInt(); // total in ₹
    const double coinConversionRate = 1; // 1 coin = ₹1 (change later if needed)
    final coinsEarned = (finalTotal * 0.05).floor(); // 5% bonus coins

    // Assume you fetch wallet balance (in coins) dynamically from userController later
    final walletBalanceCoins = 2450.0; // example only

    // Calculate coins required for this booking
    final requiredCoins = finalTotal / coinConversionRate;

    // Deduct only the coins needed for the booking, not the full balance
    final walletDeductionCoins =
        paymentMethod == "wallet"
            ? (requiredCoins <= walletBalanceCoins
                ? requiredCoins
                : walletBalanceCoins)
            : 0;

    // If wallet covers full cost, no cash payment
    final amountToPay =
        paymentMethod == "wallet"
            ? (requiredCoins <= walletBalanceCoins
                ? 0
                : (finalTotal - (walletBalanceCoins * coinConversionRate)))
            : finalTotal;

    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A1F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: const [
          Icon(Icons.payment, color: Color(0xFF9B5DE5)),
          SizedBox(width: 10),
          Text("Confirm Payment", style: TextStyle(color: Colors.white)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Booking Summary:",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 10),

          // TOTAL AMOUNT (always ₹)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Amount:",
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                "₹$finalTotal",
                style: const TextStyle(
                  color: Color(0xFF9B5DE5),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // WALLET DEDUCTION (only if using wallet)
          if (paymentMethod == "wallet") ...[
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Wallet Deduction:",
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  "-${walletDeductionCoins.toStringAsFixed(0)} Coins",
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 5),

          // AMOUNT TO PAY (if any)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Amount to Pay:",
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                paymentMethod == "wallet"
                    ? (amountToPay == 0
                        ? "0 Coins"
                        : "₹${amountToPay.toStringAsFixed(0)}")
                    : "₹$finalTotal",
                style: const TextStyle(
                  color: Color(0xFF9B5DE5),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(color: Colors.white24),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF9B5DE5).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF9B5DE5).withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                Text(
                  "You'll earn $coinsEarned bonus coins!",
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF9B5DE5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Confirm & Pay",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  // Payment Confirmation Dialog
  // Widget _buildPaymentConfirmationDialog() {
  //   final finalTotal = selectedPrice.toInt();
  //   final coinsEarned = (finalTotal * 0.05).floor();
  //   final walletBalance = 2450; // replace with actual from userController
  //   final walletDeduction =
  //       paymentMethod == "wallet"
  //           ? (finalTotal <= walletBalance ? finalTotal : walletBalance)
  //           : 0;
  //   final amountToPay = paymentMethod == "wallet" ? 0 : finalTotal;

  //   return AlertDialog(
  //     backgroundColor: const Color(0xFF1A1A1F),
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  //     title: const Row(
  //       children: [
  //         Icon(Icons.payment, color: Color(0xFF9B5DE5)),
  //         SizedBox(width: 10),
  //         Text("Confirm Payment", style: TextStyle(color: Colors.white)),
  //       ],
  //     ),
  //     content: Column(
  //       mainAxisSize: MainAxisSize.min,
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           "Booking Summary:",
  //           style: TextStyle(color: Colors.white70),
  //         ),
  //         const SizedBox(height: 10),
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             const Text(
  //               "Total Amount:",
  //               style: TextStyle(color: Colors.white70),
  //             ),
  //             Text(
  //               "₹$finalTotal",
  //               style: const TextStyle(
  //                 color: Color(0xFF9B5DE5),
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ],
  //         ),
  //         if (walletDeduction > 0) ...[
  //           const SizedBox(height: 5),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               const Text(
  //                 "Wallet Deduction:",
  //                 style: TextStyle(color: Colors.white70),
  //               ),
  //               Text(
  //                 "-₹$walletDeduction",
  //                 style: const TextStyle(
  //                   color: Colors.amber,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //         const SizedBox(height: 5),
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             const Text(
  //               "Amount to Pay:",
  //               style: TextStyle(color: Colors.white70),
  //             ),
  //             Text(
  //               "₹$amountToPay",
  //               style: const TextStyle(
  //                 color: Color(0xFF9B5DE5),
  //                 fontWeight: FontWeight.bold,
  //                 fontSize: 18,
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 10),
  //         const Divider(color: Colors.white24),
  //         const SizedBox(height: 10),
  //         Container(
  //           padding: const EdgeInsets.all(12),
  //           decoration: BoxDecoration(
  //             color: const Color(0xFF9B5DE5).withOpacity(0.1),
  //             borderRadius: BorderRadius.circular(12),
  //             border: Border.all(
  //               color: const Color(0xFF9B5DE5).withOpacity(0.3),
  //             ),
  //           ),
  //           child: Row(
  //             children: [
  //               const Icon(Icons.stars, color: Colors.amber, size: 20),
  //               const SizedBox(width: 8),
  //               Text(
  //                 "You'll earn $coinsEarned bonus coins!",
  //                 style: const TextStyle(color: Colors.white),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //     actions: [
  //       TextButton(
  //         onPressed: () => Navigator.pop(context, false),
  //         child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
  //       ),
  //       ElevatedButton(
  //         onPressed: () => Navigator.pop(context, true),
  //         style: ElevatedButton.styleFrom(
  //           backgroundColor: const Color(0xFF9B5DE5),
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //         ),
  //         child: const Text(
  //           "Confirm & Pay",
  //           style: TextStyle(color: Colors.white),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final station = widget.station;

    // Get unique vehicle models from available batteries
    final vehicleModels = availableBatteries.map((b) => b.vehicleName).toSet();

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.purpleAccent,
                    ),
                  ),
                  const Text(
                    "Back",
                    style: TextStyle(color: Colors.purpleAccent, fontSize: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Header
              const Text(
                "Book Battery Swap",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Select your vehicle and battery pack",
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 20),

              // Station Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.battery_charging_full,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            station.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            station.address,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Service: Battery Swap",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Vehicle Selection
              const Text(
                "Select Your Vehicle Model",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children:
                    vehicleModels.map((vehicle) {
                      final isSelected = selectedVehicle == vehicle;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedVehicle = vehicle;
                            selectedBattery = null;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? const Color(0xFF9B5DE5)
                                    : Colors.grey[850],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            vehicle,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 20),

              // Battery Selection
              if (selectedVehicle != null) ...[
                const Text(
                  "Select Battery Pack",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Column(
                  children:
                      availableBatteries
                          .where((b) => b.vehicleName == selectedVehicle)
                          .map((battery) {
                            final isSelected = selectedBattery == battery;
                            return GestureDetector(
                              onTap: () {
                                setState(() => selectedBattery = battery);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color:
                                      isSelected
                                          ? const Color(0xFF9B5DE5)
                                          : Colors.grey[850],
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          battery.vehicleName,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          "Estimated Time: ${battery.estimatedTime} mins",
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        Text(
                                          "Available: ${battery.available}/${battery.total}",
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      "₹${battery.swapPrice.toStringAsFixed(0)}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          })
                          .toList(),
                ),
                const SizedBox(height: 20),
              ],

              // Date & Time Selection (NEW)
              if (selectedBattery != null) ...[
                dateTimeSelection(),
                const SizedBox(height: 20),
              ],

              // Payment Options
              const Text(
                "Payment Method",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              paymentOption(
                "UPI Payment",
                "Google Pay, PhonePe, Paytm",
                "upi",
                Colors.purple,
                Icons.payment,
              ),
              const SizedBox(height: 10),
              paymentOption(
                "AMPORA Wallet",
                "Balance: $coins",
                "wallet",
                Colors.cyan,
                Icons.account_balance_wallet,
              ),

              const SizedBox(height: 25),

              // Booking Summary
              if (selectedBattery != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF9B5DE5).withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Booking Summary",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      summaryRow("Station", station.name),
                      summaryRow("Date", selectedDate),
                      summaryRow("Time Slot", selectedSlot ?? "--"),
                      summaryRow("Vehicle", selectedVehicle ?? "--"),
                      summaryRow("Battery", selectedBattery!.vehicleName),
                      summaryRow(
                        "Est. Time",
                        "${selectedBattery!.estimatedTime} mins",
                      ),
                      summaryRow("Payment", paymentMethod.toUpperCase()),
                      summaryRow(
                        "Total",
                        "₹${selectedPrice.toStringAsFixed(0)}",
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Confirm Button
              if (selectedBattery != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        selectedSlot != null ? handleConfirmBooking : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9B5DE5),
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Confirm Swap - ₹${selectedPrice.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Date & Time Selection Widget (NEW)
  Widget dateTimeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Select Date",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children:
                dates.map((date) {
                  bool selected = date == selectedDate;
                  return GestureDetector(
                    onTap: () => setState(() => selectedDate = date),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            selected
                                ? const Color(0xFF9B5DE5)
                                : Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        date,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Time Slot Selection
        const Text(
          "Select Time Slot",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              timeSlots.map((slot) {
                bool isSelected = slot['time'] == selectedSlot;
                bool isAvailable = slot['available'];

                return GestureDetector(
                  onTap:
                      isAvailable
                          ? () => setState(() => selectedSlot = slot['time'])
                          : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isAvailable
                              ? (isSelected
                                  ? const Color(0xFF9B5DE5)
                                  : Colors.grey[850])
                              : Colors.grey[700],
                      borderRadius: BorderRadius.circular(12),
                      border:
                          isSelected
                              ? Border.all(
                                color: const Color(0xFF9B5DE5),
                                width: 2,
                              )
                              : null,
                      boxShadow:
                          isSelected
                              ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF9B5DE5,
                                  ).withOpacity(0.4),
                                  blurRadius: 8,
                                ),
                              ]
                              : [],
                    ),
                    child: Text(
                      slot['time'],
                      style: TextStyle(
                        color: isAvailable ? Colors.white : Colors.white38,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget paymentOption(
    String title,
    String subtitle,
    String type,
    Color color,
    IconData icon,
  ) {
    bool selected = paymentMethod == type;
    return GestureDetector(
      onTap: () => setState(() => paymentMethod = type),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[850],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.grey[700]!,
            width: selected ? 2 : 1,
          ),
          boxShadow:
              selected
                  ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10)]
                  : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (selected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              ),
          ],
        ),
      ),
    );
  }

  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
