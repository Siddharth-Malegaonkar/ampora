import 'dart:developer';
import 'dart:ui';
import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/view/AddStation_Screen.dart';
import 'package:ampora/view/BottomNavigation_Screen.dart';
import 'package:ampora/view/Signup_Screen.dart';
import 'package:ampora/view/StationAdmin_Screen.dart';
import 'package:ampora/view/SuperAdmin_Screen.dart';
import 'package:ampora/view/custom_snackbar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  UserController userController = UserController();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool obscurePassword = true;
  bool rememberMe = false;
  bool _isLoading = false;

  // Focus states
  bool emailFocused = false;
  bool passwordFocused = false;

  // Super Admin Email (Fixed)
  static const String SUPER_ADMIN_EMAIL = "superadmin@gmail.com";

  /// Handle Login with Role-Based Navigation
  Future<void> handleLogin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      CustomSnackbar.show(
        context,
        "Please enter email and password",
        isSuccess: false,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Sign in with Firebase Auth
      UserCredential userCredential = await _firebaseAuth
          .signInWithEmailAndPassword(
            email: emailController.text.trim().toLowerCase(),
            password: passwordController.text.trim(),
          );

      final String userId = userCredential.user!.uid;
      final String userEmail = userCredential.user!.email!.toLowerCase();

      // Check if Super Admin
      if (userEmail == SUPER_ADMIN_EMAIL) {
        await _navigateToSuperAdmin(userId, userEmail);
        return;
      }

      // Get user role from Firestore
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (!userDoc.exists) {
        // User document doesn't exist - might be a new station admin
        // Check in StationDetails collection
        QuerySnapshot stationQuery =
            await _firestore
                .collection('StationDetails')
                .where('adminEmail', isEqualTo: userEmail)
                .limit(1)
                .get();

        if (stationQuery.docs.isNotEmpty) {
          // This is a station admin
          await _navigateToStationAdmin(
            userId,
            userEmail,
            stationQuery.docs.first.id,
          );
        } else {
          // Unknown user
          await _firebaseAuth.signOut();
          CustomSnackbar.show(
            context,
            "User not found in database",
            isSuccess: false,
          );
        }
        return;
      }

      // Get user role
      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
      String role = userData['role'] ?? 'user';

      // Navigate based on role
      if (role == 'stationAdmin') {
        // Find the station for this admin
        QuerySnapshot stationQuery =
            await _firestore
                .collection('StationDetails')
                .where('adminEmail', isEqualTo: userEmail)
                .limit(1)
                .get();

        if (stationQuery.docs.isNotEmpty) {
          await _navigateToStationAdmin(
            userId,
            userEmail,
            stationQuery.docs.first.id,
          );
        } else {
          CustomSnackbar.show(
            context,
            "No station found for this admin",
            isSuccess: false,
          );
        }
      } else {
        // Regular user
        await _navigateToUserHome(userId, userData);
      }
    } on FirebaseAuthException catch (error) {
      setState(() => _isLoading = false);
      String errorMessage = "Login failed";

      switch (error.code) {
        case 'user-not-found':
          errorMessage = "No user found with this email";
          break;
        case 'wrong-password':
          errorMessage = "Incorrect password";
          break;
        case 'invalid-email':
          errorMessage = "Invalid email address";
          break;
        case 'user-disabled':
          errorMessage = "This account has been disabled";
          break;
        default:
          errorMessage = error.message ?? "Login failed";
      }

      CustomSnackbar.show(context, errorMessage, isSuccess: false);
    } catch (e) {
      setState(() => _isLoading = false);
      CustomSnackbar.show(context, "An error occurred: $e", isSuccess: false);
      log("Login error: $e");
    }
  }

  /// Navigate to Super Admin Screen
  Future<void> _navigateToSuperAdmin(String userId, String email) async {
    // Save to SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', userId);
    await prefs.setString('email', email);
    await prefs.setString('role', 'superAdmin');
    await prefs.setBool('loginFlag', true);

    setState(() => _isLoading = false);

    CustomSnackbar.show(context, "Welcome Super Admin! 👑", isSuccess: true);

    emailController.clear();
    passwordController.clear();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SuperAdminStationScreen()),
    );
  }

  /// Navigate to Station Admin Screen
  Future<void> _navigateToStationAdmin(
    String userId,
    String email,
    String stationId,
  ) async {
    // Save to SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', userId);
    await prefs.setString('email', email);
    await prefs.setString('role', 'stationAdmin');
    await prefs.setString('stationId', stationId);
    await prefs.setBool('loginFlag', true);

    setState(() => _isLoading = false);

    CustomSnackbar.show(context, "Welcome Station Admin! 🔌", isSuccess: true);

    emailController.clear();
    passwordController.clear();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const StationAdminScreen()),
    );
  }

  /// Navigate to Regular User Home
  Future<void> _navigateToUserHome(
    String userId,
    Map<String, dynamic> userData,
  ) async {
    // Save to SharedPreferences
    await userController.setSharedPrefData({
      'uid': userId,
      'first_name': userData['first_name'] ?? userData['firstName'] ?? '',
      'last_name': userData['last_name'] ?? userData['lastName'] ?? '',
      'email': userData['email'] ?? '',
      'role': userData['role'] ?? 'user',
      'loginFlag': true,
      'sessions': userData['sessions'] ?? 0,
      'swaps': userData['swaps'] ?? 0,
      'coins': userData['coins'] ?? 0,
    });

    setState(() => _isLoading = false);

    CustomSnackbar.show(context, "Welcome back! ⚡", isSuccess: true);

    emailController.clear();
    passwordController.clear();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const BottomnavigationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Solid BG
          Container(decoration: const BoxDecoration(color: Color(0xFF0C0C0E))),

          // Blurred Gradient Circle
          Center(
            child: Container(
              width: 500,
              height: 800,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26843500),
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF9B5DE5).withOpacity(0.25),
                    Colors.transparent,
                  ],
                  radius: 1.2,
                  center: Alignment.center,
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          // Main Content
          Positioned(
            top: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/logoimg.png"),
                      fit: BoxFit.contain,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromARGB(
                          255,
                          242,
                          175,
                          255,
                        ).withOpacity(0.2),
                        blurRadius: 12,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // AMPORA Title
                SizedBox(
                  width: 382,
                  height: 42,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Text(
                      "AMPORA",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        fontFamily: "Arimo",
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 0.1),

                // Subtitle
                SizedBox(
                  width: 382,
                  height: 24,
                  child: const Text(
                    "Sign in to continue to AMPORA",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFC4C4C4),
                      fontSize: 14,
                      fontFamily: "Arimo",
                    ),
                  ),
                ),
                SizedBox(height: 30),

                // Email Label
                SizedBox(
                  width: 340,
                  child: const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Email",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Arimo",
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                // Email TextField
                Focus(
                  onFocusChange: (hasFocus) {
                    setState(() {
                      emailFocused = hasFocus;
                    });
                  },
                  child: Container(
                    width: 350,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1F),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(23),
                        right: Radius.circular(23),
                      ),
                      border: Border.all(
                        color:
                            emailFocused
                                ? const Color(0xFF9B5DE5)
                                : const Color(0xFF9B5DE5).withOpacity(0.35),
                        width: 1.5,
                      ),
                      boxShadow:
                          emailFocused
                              ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF9B5DE5,
                                  ).withOpacity(0.6),
                                  blurRadius: 12,
                                  spreadRadius: 3,
                                ),
                              ]
                              : [],
                    ),
                    child: TextField(
                      style: TextStyle(color: Colors.white, fontSize: 14),
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: Color(0xFF9B5DE5),
                          size: 20,
                        ),
                        hintText: "your@gmail.com",
                        hintStyle: TextStyle(
                          color: Color(0xFFC4C4C4),
                          fontSize: 14,
                          fontFamily: "Arimo",
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 13),

                // Password Label
                SizedBox(
                  width: 340,
                  child: const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Password",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Arimo",
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                // Password TextField
                Focus(
                  onFocusChange: (hasFocus) {
                    setState(() {
                      passwordFocused = hasFocus;
                    });
                  },
                  child: Container(
                    width: 350,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1F),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(23),
                        right: Radius.circular(23),
                      ),
                      border: Border.all(
                        color:
                            passwordFocused
                                ? const Color(0xFF9B5DE5)
                                : const Color(0xFF9B5DE5).withOpacity(0.35),
                        width: 1.5,
                      ),
                      boxShadow:
                          passwordFocused
                              ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF9B5DE5,
                                  ).withOpacity(0.6),
                                  blurRadius: 12,
                                  spreadRadius: 3,
                                ),
                              ]
                              : [],
                    ),
                    child: TextField(
                      obscureText: obscurePassword,
                      controller: passwordController,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: Color(0xFF9B5DE5),
                          size: 20,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Color(0xFF9B5DE5),
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                        ),
                        hintText: "Enter your password",
                        hintStyle: const TextStyle(
                          color: Color(0xFFC4C4C4),
                          fontSize: 14,
                          fontFamily: "Arimo",
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 2),

                // Remember me & Forgot password
                SizedBox(
                  width: 350,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: rememberMe,
                            onChanged: (value) {
                              setState(() {
                                rememberMe = value ?? false;
                              });
                            },
                            activeColor: const Color(0xFF9B5DE5),
                            checkColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white,
                              width: 1,
                            ),
                          ),
                          const Text(
                            "Remember me",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontFamily: "Arimo",
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          // TODO: Implement forgot password
                        },
                        child: Text(
                          "Forgot Password?",
                          style: TextStyle(
                            color: Color(0xFF9B5DE5),
                            fontSize: 13,
                            fontFamily: "Arimo",
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Sign In Button
                GestureDetector(
                  onTap: _isLoading ? null : handleLogin,
                  child: Container(
                    width: 350,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(23),
                        right: Radius.circular(23),
                      ),
                      gradient: LinearGradient(
                        colors:
                            _isLoading
                                ? [Colors.grey, Colors.grey]
                                : [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF9B5DE5).withOpacity(0.7),
                          blurRadius: 16,
                          spreadRadius: 3,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child:
                          _isLoading
                              ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              )
                              : const Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.only(left: 20),
                                  child: Text(
                                    "SIGN IN",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      letterSpacing: 0.4,
                                      fontFamily: "Arimo",
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                    ),
                  ),
                ),

                SizedBox(height: 25),

                // Divider
                SizedBox(
                  width: 350,
                  child: Row(
                    children: const [
                      Expanded(
                        child: Divider(thickness: 1, color: Color(0xFFC4C4C4)),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          "or sign in with",
                          style: TextStyle(
                            color: Color(0xFF9B5DE5),
                            fontSize: 13,
                            fontFamily: "Arimo",
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(thickness: 1, color: Color(0xFFC4C4C4)),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Create Account
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(
                        color: Color(0xFFC4C4C4),
                        fontSize: 11.5,
                        fontFamily: "Arimo",
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SignUpPage()),
                        );
                      },
                      child: const Text(
                        "Create account",
                        style: TextStyle(
                          color: Color(0xFF9B5DE5),
                          fontSize: 11.5,
                          fontFamily: "Arimo",
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),

                // Add Station Button
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return AddStationScreen();
                        },
                      ),
                    );
                  },
                  child: Container(
                    width: 350,
                    height: 56,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF2A2A35)),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(23),
                        right: Radius.circular(23),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_business,
                          color: Color(0xFF9B5DE5),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Add Station",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontFamily: "Arimo",
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFF9B5DE5)),
              ),
            ),
        ],
      ),
    );
  }
}
