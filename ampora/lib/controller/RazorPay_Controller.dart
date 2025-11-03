import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RazorpayController {
  late Razorpay _razorpay;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Store coins value temporarily
  int _purchasedCoins = 0;
  String _purchaseUid = '';

  // Callback functions
  Function(int coins)? onPaymentSuccess;
  Function()? onPaymentError;

  RazorpayController() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  // Open Razorpay payment gateway
  void openCheckout({
    required int amount, // Amount in rupees
    required int coins,
    required String userName,
    required String userEmail,
    required String userPhone,
    required String uid,
  }) {
    // Store values for use in success callback
    _purchasedCoins = coins;
    _purchaseUid = uid;

    var options = {
      'key': 'rzp_test_Rb279FQ6iSuQvv', // Replace with your Razorpay Key ID
      'amount': amount * 100, // Razorpay accepts amount in paise
      'name': 'AMPORA Coins',
      'description': '$coins AMPORA Coins',
      'prefill': {'contact': userPhone, 'email': userEmail, 'name': userName},
      'theme': {'color': '#9B5DE5'},
      'notes': {
        'uid': uid,
        'coins': coins.toString(),
        'purchase_type': 'coin_package',
      },
    };

    try {
      _razorpay.open(options);
      log("🔓 Razorpay checkout opened for $coins coins");
    } catch (e) {
      log("❌ Error opening Razorpay: $e");
      Fluttertoast.showToast(
        msg: "Error opening payment gateway",
        backgroundColor: Colors.red,
      );
    }
  }

  // Handle successful payment
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    log("✅ Payment Success: ${response.paymentId}");
    log("💰 Adding $_purchasedCoins coins to user $_purchaseUid");

    try {
      // Use the stored coins value
      int coins = _purchasedCoins;

      if (coins == 0) {
        log("⚠️ Warning: Coins value is 0!");
        return;
      }

      // Save transaction to Firestore
      await _saveTransaction(
        paymentId: response.paymentId ?? '',
        orderId: response.orderId ?? '',
        signature: response.signature ?? '',
        coins: coins,
        uid: _purchaseUid,
        status: 'success',
      );

      // Update user coins in Firestore
      await updateUserCoins(uid: _purchaseUid, coinsToAdd: coins);

      Fluttertoast.showToast(
        msg: "✅ Payment Successful! $coins coins added",
        backgroundColor: Colors.green,
        toastLength: Toast.LENGTH_LONG,
      );

      // Trigger success callback
      if (onPaymentSuccess != null) {
        onPaymentSuccess!(coins);
      }

      // Reset stored values
      _purchasedCoins = 0;
      _purchaseUid = '';
    } catch (e) {
      log("❌ Error handling payment success: $e");
      Fluttertoast.showToast(
        msg:
            "Payment successful but error updating coins. Please contact support.",
        backgroundColor: Colors.orange,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  // Handle payment error
  void _handlePaymentError(PaymentFailureResponse response) {
    log("❌ Payment Error: ${response.code} - ${response.message}");

    // Reset stored values
    _purchasedCoins = 0;
    _purchaseUid = '';

    Fluttertoast.showToast(
      msg: "Payment Failed: ${response.message}",
      backgroundColor: Colors.red,
      toastLength: Toast.LENGTH_LONG,
    );

    // Trigger error callback
    if (onPaymentError != null) {
      onPaymentError!();
    }
  }

  // Handle external wallet
  void _handleExternalWallet(ExternalWalletResponse response) {
    log("💳 External Wallet: ${response.walletName}");

    Fluttertoast.showToast(
      msg: "External Wallet: ${response.walletName}",
      backgroundColor: Colors.blue,
    );
  }

  // Save transaction to Firestore
  Future<void> _saveTransaction({
    required String paymentId,
    required String orderId,
    required String signature,
    required int coins,
    required String uid,
    required String status,
  }) async {
    try {
      await _firestore.collection('transactions').add({
        'payment_id': paymentId,
        'order_id': orderId,
        'signature': signature,
        'coins': coins,
        'uid': uid,
        'status': status,
        'timestamp': FieldValue.serverTimestamp(),
      });
      log("📝 Transaction saved to Firestore");
    } catch (e) {
      log("❌ Error saving transaction: $e");
    }
  }

  // Update user coins in Firestore
  Future<void> updateUserCoins({
    required String uid,
    required int coinsToAdd,
  }) async {
    try {
      log("🔄 Updating coins in Firestore for user: $uid");
      DocumentReference userDoc = _firestore.collection('users').doc(uid);

      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userDoc);

        if (!snapshot.exists) {
          log("⚠️ User document doesn't exist, creating it...");
          // Create the document if it doesn't exist
          transaction.set(userDoc, {
            'coins': coinsToAdd,
            'last_purchase': FieldValue.serverTimestamp(),
            'created_at': FieldValue.serverTimestamp(),
          });
        } else {
          int currentCoins = snapshot.get('coins') ?? 0;
          int newCoins = currentCoins + coinsToAdd;

          log(
            "💰 Current coins: $currentCoins, Adding: $coinsToAdd, New total: $newCoins",
          );

          transaction.update(userDoc, {
            'coins': newCoins,
            'last_purchase': FieldValue.serverTimestamp(),
          });
        }
      });

      log("✅ User coins updated in Firestore successfully");
    } catch (e) {
      log("❌ Error updating user coins in Firestore: $e");
      throw e; // Re-throw to handle in calling function
    }
  }

  // Dispose Razorpay
  void dispose() {
    _razorpay.clear();
  }
}
