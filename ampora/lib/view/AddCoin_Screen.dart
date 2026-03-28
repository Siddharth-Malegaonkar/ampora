import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:ampora/controller/RazorPay_Controller.dart';
import 'package:ampora/controller/User_Controller.dart';

class AddCoinsScreen extends StatefulWidget {
  final UserController userController;

  const AddCoinsScreen({Key? key, required this.userController})
    : super(key: key);

  @override
  State<AddCoinsScreen> createState() => _AddCoinsScreenState();
}

class _AddCoinsScreenState extends State<AddCoinsScreen> {
  late RazorpayController _razorpayController;
  bool _isProcessing = false;

  // Coin packages with pricing
  final List<Map<String, dynamic>> coinPackages = [
    {'coins': 100, 'price': 99, 'popular': false, 'bonus': 0},
    {'coins': 500, 'price': 449, 'popular': true, 'bonus': 5},
    {'coins': 1000, 'price': 849, 'popular': false, 'bonus': 15},
    {'coins': 2500, 'price': 1999, 'popular': false, 'bonus': 50},
  ];

  @override
  void initState() {
    super.initState();
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    _razorpayController = RazorpayController();

    // Set success callback
    _razorpayController.onPaymentSuccess = (coins) async {
      log("💰 Payment successful! Received $coins coins");
      log("📊 Current coins before update: ${widget.userController.coins}");

      try {
        setState(() {
          _isProcessing = true;
        });

        // Calculate new coin amount
        int newCoins = widget.userController.coins + coins;
        log("📊 New coins will be: $newCoins");

        // Update local user controller first
        await widget.userController.updateUserStats(
          newSessions: null,
          newSwaps: null,
          newCoins: newCoins,
        );
        log("✅ Local stats updated");

        // Reload shared preferences to ensure data is fresh
        await widget.userController.getSharedPrefData();
        log(
          "✅ SharedPreferences reloaded. New coins: ${widget.userController.coins}",
        );

        setState(() {
          _isProcessing = false;
        });

        // Show success dialog
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 28),
                      SizedBox(width: 12),
                      Text('Success!'),
                    ],
                  ),
                  content: Text(
                    '$coins AMPORA Coins added successfully!\n\nYour new balance: ${widget.userController.coins} coins',
                    style: TextStyle(fontSize: 15),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(
                          context,
                          true,
                        ); // Go back to previous screen
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Color(0xFF9B5DE5),
                      ),
                      child: Text(
                        'OK',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
          );
        }
      } catch (e) {
        log("❌ Error in success callback: $e");
        setState(() {
          _isProcessing = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Payment successful but error updating locally. Coins will sync soon.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    };

    // Set error callback
    _razorpayController.onPaymentError = () {
      setState(() {
        _isProcessing = false;
      });
    };
  }

  void _handlePurchase(Map<String, dynamic> package) {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    int totalCoins = package['coins'] + package['bonus'];

    _razorpayController.openCheckout(
      amount: package['price'],
      coins: totalCoins,
      userName:
          '${widget.userController.firstName} ${widget.userController.lastName}',
      userEmail: widget.userController.email,
      userPhone: '1234567890', // You should add phone number to UserController
      uid: widget.userController.uid,
    );

    // Reset processing state after a delay (in case user closes payment)
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _razorpayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Add AMPORA Coins',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current Balance Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF9B5DE5).withOpacity(0.3),
                        blurRadius: 30,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.coins,
                            color: Colors.white,
                            size: 28,
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Current Balance',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text(
                        '${widget.userController.coins}',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'AMPORA Coins',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 32),

                // Section Title
                Text(
                  'Choose a Package',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Select the best package for your needs',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),

                SizedBox(height: 20),

                // Coin Packages
                ...coinPackages.map((package) => _buildCoinPackage(package)),

                SizedBox(height: 20),

                // Info Card
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.info,
                        color: Colors.blue.shade700,
                        size: 24,
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Secure Payment',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.blue.shade900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'All transactions are encrypted and secure. Powered by Razorpay.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 100),
              ],
            ),
          ),

          // Loading Overlay
          if (_isProcessing)
            Container(
              color: Colors.black45,
              child: Center(
                child: Card(
                  margin: EdgeInsets.all(40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF9B5DE5),
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Processing Payment...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Please wait',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCoinPackage(Map<String, dynamic> package) {
    bool isPopular = package['popular'];
    int totalCoins = package['coins'] + package['bonus'];

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isPopular ? Color(0xFF9B5DE5) : Colors.grey.shade200,
                width: isPopular ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      isPopular
                          ? Color(0xFF9B5DE5).withOpacity(0.1)
                          : Colors.black12,
                  blurRadius: isPopular ? 20 : 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Coin Icon
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(0xFF9B5DE5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.coins,
                    color: Color(0xFF9B5DE5),
                    size: 32,
                  ),
                ),

                SizedBox(width: 16),

                // Coin Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${package['coins']} Coins',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          // if (package['bonus'] > 0) ...[
                          //   SizedBox(width: 8),
                          //   Container(
                          //     padding: EdgeInsets.symmetric(
                          //       horizontal: 5,
                          //       vertical: 4,
                          //     ),
                          //     decoration: BoxDecoration(
                          //       color: Colors.green.shade100,
                          //       borderRadius: BorderRadius.circular(8),
                          //     ),
                          //     child: Text(
                          //       '+${package['bonus']} Bonus',
                          //       style: TextStyle(
                          //         fontSize: 11,
                          //         fontWeight: FontWeight.w600,
                          //         color: Colors.green.shade700,
                          //       ),
                          //     ),
                          //   ),
                          // ],
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        '₹${package['price']}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF9B5DE5),
                        ),
                      ),
                    ],
                  ),
                ),

                // Buy Button
                ElevatedButton(
                  onPressed:
                      _isProcessing ? null : () => _handlePurchase(package),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF9B5DE5),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Buy',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),

          // Popular Badge
          if (isPopular)
            Positioned(
              top: -10,
              left: 20,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF9B5DE5).withOpacity(0.3),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '🔥 POPULAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
