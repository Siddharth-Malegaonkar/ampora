import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/modal/BatteryModal.dart';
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

  List<Battery> get availableBatteries =>
      widget.controller.getAvailableBatteries(widget.station);

  double get selectedPrice => selectedBattery?.swapPrice ?? 0;

  void handleConfirmBooking() {
    setState(() => showConfirmation = true);
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.popUntil(context, (route) => route.isFirst);
    });
  }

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
                          Text(
                            "Service: Battery Swap",
                            style: const TextStyle(color: Colors.white70),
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
              ],
              const SizedBox(height: 20),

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
                "Balance: ₹2,450",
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
                      summaryRow("Vehicle", selectedVehicle ?? "--"),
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
                    onPressed: handleConfirmBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9B5DE5),
                      padding: const EdgeInsets.all(16),
                    ),
                    child: Text(
                      "Confirm Swap - ₹${selectedPrice.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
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
