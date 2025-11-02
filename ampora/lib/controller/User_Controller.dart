// import 'dart:developer';
// import 'dart:io';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class UserController {
//   String email = "";
//   String passwd = "";
//   bool isUserLoggedIn = false;
//   String uid = "";
//   String firstName = "";
//   String lastName = "";
//   String role = "";
//   String profileImageUrl = "";
//   int sessions = 0;
//   int swaps = 0;
//   int coins = 0;

//   FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
//   FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   //SET DATA
//   Future<void> setSharedPrefData(Map<String, dynamic> obj) async {
//     SharedPreferences sharedPreferencesObj =
//         await SharedPreferences.getInstance();

//     // Save email
//     if (obj['email'] != null) {
//       await sharedPreferencesObj.setString("email", obj['email']);
//     }

//     // Save password (optional, not recommended for security)
//     if (obj['password'] != null) {
//       await sharedPreferencesObj.setString("password", obj['password']);
//     }

//     // Save login flag
//     if (obj['loginFlag'] != null) {
//       await sharedPreferencesObj.setBool("isUserLoggedIn", obj['loginFlag']);
//     }

//     // Save uid
//     if (obj['uid'] != null) {
//       await sharedPreferencesObj.setString("uid", obj['uid']);
//     }

//     // Save first name
//     if (obj['first_name'] != null) {
//       await sharedPreferencesObj.setString("first_name", obj['first_name']);
//     }

//     // Save last name
//     if (obj['last_name'] != null) {
//       await sharedPreferencesObj.setString("last_name", obj['last_name']);
//     }

//     // Save role
//     if (obj['role'] != null) {
//       await sharedPreferencesObj.setString("role", obj['role']);
//     }

//     // Save profile image URL
//     if (obj['profile_image_url'] != null) {
//       await sharedPreferencesObj.setString(
//         "profile_image_url",
//         obj['profile_image_url'],
//       );
//     }

//     // Save sessions (as int)
//     if (obj['sessions'] != null) {
//       await sharedPreferencesObj.setInt(
//         "sessions",
//         obj['sessions'] is int
//             ? obj['sessions']
//             : int.tryParse(obj['sessions'].toString()) ?? 0,
//       );
//     }

//     // Save swaps (as int)
//     if (obj['swaps'] != null) {
//       await sharedPreferencesObj.setInt(
//         "swaps",
//         obj['swaps'] is int
//             ? obj['swaps']
//             : int.tryParse(obj['swaps'].toString()) ?? 0,
//       );
//     }

//     // Save coins (as int)
//     if (obj['coins'] != null) {
//       await sharedPreferencesObj.setInt(
//         "coins",
//         obj['coins'] is int
//             ? obj['coins']
//             : int.tryParse(obj['coins'].toString()) ?? 0,
//       );
//     }
//   }

//   //GET DATA
//   Future<void> getSharedPrefData() async {
//     SharedPreferences sharedPreferencesObj =
//         await SharedPreferences.getInstance();
//     email = sharedPreferencesObj.getString("email") ?? "";
//     passwd = sharedPreferencesObj.getString("password") ?? "";
//     isUserLoggedIn = sharedPreferencesObj.getBool("isUserLoggedIn") ?? false;
//     uid = sharedPreferencesObj.getString("uid") ?? "";
//     firstName = sharedPreferencesObj.getString("first_name") ?? "";
//     lastName = sharedPreferencesObj.getString("last_name") ?? "";
//     role = sharedPreferencesObj.getString("role") ?? "";
//     profileImageUrl = sharedPreferencesObj.getString("profile_image_url") ?? "";
//     sessions = sharedPreferencesObj.getInt("sessions") ?? 0;
//     swaps = sharedPreferencesObj.getInt("swaps") ?? 0;
//     coins = sharedPreferencesObj.getInt("coins") ?? 0;
//   }

//   // Upload profile image
//   Future<String?> uploadProfileImage({
//     required String uid,
//     required File selectedFile,
//   }) async {
//     try {
//       log("Uploading profile image to Firebase...");
//       String fileName = 'profile_$uid.jpg';
//       final ref = _firebaseStorage.ref().child("profile_images/$fileName");

//       await ref.putFile(selectedFile);

//       // Get download URL
//       String downloadUrl = await ref.getDownloadURL();
//       log("Profile image uploaded successfully: $downloadUrl");

//       return downloadUrl;
//     } catch (e) {
//       log("Error uploading profile image: $e");
//       return null;
//     }
//   }

//   // Download profile image URL from Firestore
//   Future<String?> getProfileImageUrl({required String uid}) async {
//     try {
//       log("Getting profile image URL from Firestore...");
//       DocumentSnapshot doc =
//           await _firestore.collection("users").doc(uid).get();

//       if (doc.exists) {
//         Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;
//         String? imageUrl = data?['profile_image_url'];
//         log("Profile image URL retrieved: $imageUrl");
//         return imageUrl;
//       }
//       return null;
//     } catch (e) {
//       log("Error getting profile image URL: $e");
//       return null;
//     }
//   }

//   // Update profile image in Firestore
//   Future<void> updateProfileImageUrl({
//     required String uid,
//     required String imageUrl,
//   }) async {
//     try {
//       log("Updating profile image URL in Firestore...");
//       await _firestore.collection("users").doc(uid).update({
//         'profile_image_url': imageUrl,
//         'updated_at': FieldValue.serverTimestamp(),
//       });
//       log("Profile image URL updated successfully");
//     } catch (e) {
//       log("Error updating profile image URL: $e");
//     }
//   }

//   // Delete profile image
//   Future<void> deleteProfileImage({required String uid}) async {
//     try {
//       log("Deleting profile image from Firebase Storage...");
//       String fileName = 'profile_$uid.jpg';
//       final ref = _firebaseStorage.ref().child("profile_images/$fileName");

//       await ref.delete();

//       // Also update Firestore
//       await _firestore.collection("users").doc(uid).update({
//         'profile_image_url': "",
//       });

//       log("Profile image deleted successfully");
//     } catch (e) {
//       log("Error deleting profile image: $e");
//     }
//   }

// }

import 'dart:developer';
import 'dart:io';
import 'Database_Helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserController {
  String email = "";
  String passwd = "";
  bool isUserLoggedIn = false;
  String uid = "";
  String firstName = "";
  String lastName = "";
  String role = "";
  String profileImageUrl = "";
  int sessions = 0;
  int swaps = 0;
  int coins = 0;

  FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
  FirebaseFirestore _firestore = FirebaseFirestore.instance;
  DatabaseHelper _dbHelper = DatabaseHelper();

  // ==================== SHARED PREFERENCES ====================

  // SET DATA (SharedPreferences + SQLite)
  Future<void> setSharedPrefData(Map<String, dynamic> obj) async {
    SharedPreferences sharedPreferencesObj =
        await SharedPreferences.getInstance();

    // Save to SharedPreferences
    if (obj['email'] != null) {
      await sharedPreferencesObj.setString("email", obj['email']);
    }

    if (obj['password'] != null) {
      await sharedPreferencesObj.setString("password", obj['password']);
    }

    if (obj['loginFlag'] != null) {
      await sharedPreferencesObj.setBool("isUserLoggedIn", obj['loginFlag']);
    }

    if (obj['uid'] != null) {
      await sharedPreferencesObj.setString("uid", obj['uid']);
    }

    if (obj['first_name'] != null) {
      await sharedPreferencesObj.setString("first_name", obj['first_name']);
    }

    if (obj['last_name'] != null) {
      await sharedPreferencesObj.setString("last_name", obj['last_name']);
    }

    if (obj['role'] != null) {
      await sharedPreferencesObj.setString("role", obj['role']);
    }

    if (obj['profile_image_url'] != null) {
      await sharedPreferencesObj.setString(
        "profile_image_url",
        obj['profile_image_url'],
      );
    }

    if (obj['sessions'] != null) {
      await sharedPreferencesObj.setInt(
        "sessions",
        obj['sessions'] is int
            ? obj['sessions']
            : int.tryParse(obj['sessions'].toString()) ?? 0,
      );
    }

    if (obj['swaps'] != null) {
      await sharedPreferencesObj.setInt(
        "swaps",
        obj['swaps'] is int
            ? obj['swaps']
            : int.tryParse(obj['swaps'].toString()) ?? 0,
      );
    }

    if (obj['coins'] != null) {
      await sharedPreferencesObj.setInt(
        "coins",
        obj['coins'] is int
            ? obj['coins']
            : int.tryParse(obj['coins'].toString()) ?? 0,
      );
    }

    // Also save to SQLite for offline access
    if (obj['uid'] != null) {
      await _dbHelper.saveUserProfile(obj);
      log("✅ User data saved to SQLite");
    }
  }

  // GET DATA (SharedPreferences with SQLite fallback)
  Future<void> getSharedPrefData() async {
    SharedPreferences sharedPreferencesObj =
        await SharedPreferences.getInstance();

    email = sharedPreferencesObj.getString("email") ?? "";
    passwd = sharedPreferencesObj.getString("password") ?? "";
    isUserLoggedIn = sharedPreferencesObj.getBool("isUserLoggedIn") ?? false;
    uid = sharedPreferencesObj.getString("uid") ?? "";
    firstName = sharedPreferencesObj.getString("first_name") ?? "";
    lastName = sharedPreferencesObj.getString("last_name") ?? "";
    role = sharedPreferencesObj.getString("role") ?? "";
    profileImageUrl = sharedPreferencesObj.getString("profile_image_url") ?? "";
    sessions = sharedPreferencesObj.getInt("sessions") ?? 0;
    swaps = sharedPreferencesObj.getInt("swaps") ?? 0;
    coins = sharedPreferencesObj.getInt("coins") ?? 0;

    // If SharedPreferences is empty but user is logged in, try SQLite
    if (uid.isNotEmpty && firstName.isEmpty) {
      final localData = await _dbHelper.getUserProfile(uid);
      if (localData != null) {
        firstName = localData['firstName'] ?? "";
        lastName = localData['lastName'] ?? "";
        role = localData['role'] ?? "";
        profileImageUrl = localData['profileImageUrl'] ?? "";
        sessions = localData['sessions'] ?? 0;
        swaps = localData['swaps'] ?? 0;
        coins = localData['coins'] ?? 0;
        log("📦 Loaded user data from SQLite");
      }
    }
  }

  // Update user stats (both SharedPreferences and SQLite)
  Future<void> updateUserStats({
    int? newSessions,
    int? newSwaps,
    int? newCoins,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (newSessions != null) {
      sessions = newSessions;
      await prefs.setInt("sessions", sessions);
    }

    if (newSwaps != null) {
      swaps = newSwaps;
      await prefs.setInt("swaps", swaps);
    }

    if (newCoins != null) {
      coins = newCoins;
      await prefs.setInt("coins", coins);
    }

    // Update SQLite
    if (uid.isNotEmpty) {
      await _dbHelper.updateUserStats(
        uid: uid,
        sessions: newSessions,
        swaps: newSwaps,
        coins: newCoins,
      );
      log("✅ User stats updated in SQLite");
    }
  }

  // ==================== PROFILE IMAGE ====================

  // Upload profile image
  Future<String?> uploadProfileImage({
    required String uid,
    required File selectedFile,
  }) async {
    try {
      log("Uploading profile image to Firebase...");
      String fileName = 'profile_$uid.jpg';
      final ref = _firebaseStorage.ref().child("profile_images/$fileName");

      await ref.putFile(selectedFile);

      // Get download URL
      String downloadUrl = await ref.getDownloadURL();
      log("Profile image uploaded successfully: $downloadUrl");

      // Update local storage
      profileImageUrl = downloadUrl;
      await setSharedPrefData({'uid': uid, 'profile_image_url': downloadUrl});

      return downloadUrl;
    } catch (e) {
      log("Error uploading profile image: $e");
      return null;
    }
  }

  // Download profile image URL from Firestore
  Future<String?> getProfileImageUrl({required String uid}) async {
    try {
      log("Getting profile image URL from Firestore...");
      DocumentSnapshot doc =
          await _firestore.collection("users").doc(uid).get();

      if (doc.exists) {
        Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;
        String? imageUrl = data?['profile_image_url'];
        log("Profile image URL retrieved: $imageUrl");
        return imageUrl;
      }
      return null;
    } catch (e) {
      log("Error getting profile image URL: $e");
      return null;
    }
  }

  // Update profile image in Firestore
  Future<void> updateProfileImageUrl({
    required String uid,
    required String imageUrl,
  }) async {
    try {
      log("Updating profile image URL in Firestore...");
      await _firestore.collection("users").doc(uid).update({
        'profile_image_url': imageUrl,
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Update local storage
      await setSharedPrefData({'uid': uid, 'profile_image_url': imageUrl});

      log("Profile image URL updated successfully");
    } catch (e) {
      log("Error updating profile image URL: $e");
    }
  }

  // Delete profile image
  Future<void> deleteProfileImage({required String uid}) async {
    try {
      log("Deleting profile image from Firebase Storage...");
      String fileName = 'profile_$uid.jpg';
      final ref = _firebaseStorage.ref().child("profile_images/$fileName");

      await ref.delete();

      // Also update Firestore
      await _firestore.collection("users").doc(uid).update({
        'profile_image_url': "",
      });

      // Update local storage
      await setSharedPrefData({'uid': uid, 'profile_image_url': ""});

      log("Profile image deleted successfully");
    } catch (e) {
      log("Error deleting profile image: $e");
    }
  }

  // ==================== LOGOUT / CLEAR DATA ====================

  // Clear all user data (for logout)
  Future<void> clearUserData() async {
    SharedPreferences sharedPreferencesObj =
        await SharedPreferences.getInstance();
    await sharedPreferencesObj.clear();

    // Clear SQLite user data
    if (uid.isNotEmpty) {
      // Don't clear everything, just the current user's data
      await _dbHelper.clearChatHistory(uid);
      await _dbHelper.clearSearchHistory(uid);
    }

    // Reset all variables
    email = "";
    passwd = "";
    isUserLoggedIn = false;
    uid = "";
    firstName = "";
    lastName = "";
    role = "";
    profileImageUrl = "";
    sessions = 0;
    swaps = 0;
    coins = 0;

    log("🗑️ User data cleared");
  }

  // ==================== OFFLINE BOOKINGS ====================

  // Save booking for offline sync
  Future<void> saveBookingOffline(Map<String, dynamic> booking) async {
    await _dbHelper.saveBooking(booking);
    log("📦 Booking saved offline");
  }

  // Get user's bookings from local DB
  Future<List<Map<String, dynamic>>> getLocalBookings() async {
    return await _dbHelper.getUserBookings(uid);
  }

  // Sync pending bookings to server
  Future<void> syncPendingBookings() async {
    final unsyncedBookings = await _dbHelper.getUnsyncedBookings();
    log("🔄 Found ${unsyncedBookings.length} unsynced bookings");

    for (var booking in unsyncedBookings) {
      // TODO: Send to server
      // After successful upload:
      await _dbHelper.markBookingAsSynced(booking['bookingId']);
    }
  }
}
