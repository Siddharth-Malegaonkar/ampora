import 'dart:developer';

import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/view/AddStation_Screen.dart';
import 'package:ampora/view/BottomNavigation_Screen.dart';
import 'package:ampora/view/Signup_Screen.dart';
import 'package:ampora/view/StationAdmin_Screen.dart';
import 'package:ampora/view/SuperAdmin_Screen.dart';
import 'package:ampora/view/custom_snackbar.dart';
import 'package:ampora/view/home_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'dart:ui';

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

  bool obscurePassword = true;
  bool rememberMe = false;

  // Focus states
  bool emailFocused = false;
  bool passwordFocused = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Solid BG
          Container(decoration: const BoxDecoration(color: Color(0xFF0C0C0E))),

          //  Blurred Gradient Circle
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

          //Main Content
          Positioned(
            top: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                //  Logo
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

                //  Email Label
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

                //  Email TextField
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

                //Password TextField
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
                        onTap: () {},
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

                //Sign In Button
                GestureDetector(
                  onTap: () async {
<<<<<<< HEAD
                    if (emailController.text.trim().isNotEmpty &&
                        passwordController.text.trim().isNotEmpty) {
                      try {
                        UserCredential userCredentialObj =
                            await _firebaseAuth.signInWithEmailAndPassword(
                          email: emailController.text,
                          password: passwordController.text,
                        );

                        CustomSnackbar.show(context, "Login Successful", isSuccess: true);

                        emailController.clear();
                        passwordController.clear();

                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const BottomnavigationScreen()),
                        );
                      } on FirebaseAuthException catch (error) {
                        CustomSnackbar.show(context, error.message ?? "Login failed", isSuccess: false);
                      }
                    } else {
                      CustomSnackbar.show(context, "Enter Valid Data.", isSuccess: false);
                    }
                  },

=======
                    if (emailController.text.trim().isEmpty ||
                        passwordController.text.trim().isEmpty) {
                      CustomSnackbar().showCustomSnackbar(
                        context,
                        "Enter Valid Data.",
                        bgColor: Colors.red,
                      );
                      return;
                    }

                    try {
                      final email = emailController.text.trim();
                      final password = passwordController.text.trim();

                      UserCredential userCredential = await _firebaseAuth
                          .signInWithEmailAndPassword(
                            email: email,
                            password: password,
                          );

                      const superAdminEmail = "superadmin@gmail.com";

                      if (email == superAdminEmail) {
                        // Save super admin data
                        await userController.setSharedPrefData({
                          'uid': userCredential.user!.uid,
                          'email': email,
                          'role': 'superAdmin',
                          'loginFlag': true,
                          'first_name': 'Super',
                          'last_name': 'Admin',
                          'sessions': 0,
                          'swaps': 0,
                          'coins': 0,
                        });

                        CustomSnackbar().showCustomSnackbar(
                          context,
                          "Login Successful",
                          bgColor: Colors.green,
                        );

                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => SuperAdminStationScreen(),
                          ),
                        );
                      } else {
                        // Fetch user data from Firestore
                        DocumentSnapshot userDoc =
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(userCredential.user!.uid)
                                .get();

                        Map<String, dynamic>? data =
                            userDoc.data() as Map<String, dynamic>?;

                        String role = data?['role']?.toString() ?? 'normal';
                        String firstName =
                            data?['first_name']?.toString() ?? '';
                        String lastName = data?['last_name']?.toString() ?? '';
                        String userEmail =
                            data?['email']?.toString().toLowerCase() ?? email;
                        int sessions = data?['sessions'] ?? 0;
                        int swaps = data?['swaps'] ?? 0;
                        int coins = data?['coins'] ?? 0;

                        // Save complete user data
                        await userController.setSharedPrefData({
                          'uid': userCredential.user!.uid,
                          'first_name': firstName,
                          'last_name': lastName,
                          'email': userEmail,
                          'role': role,
                          'loginFlag': true,
                          'sessions': sessions,
                          'swaps': swaps,
                          'coins': coins,
                        });

                        CustomSnackbar().showCustomSnackbar(
                          context,
                          "Login Successful",
                          bgColor: Colors.green,
                        );

                        if (role == 'stationAdmin') {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => StationAdminScreen(),
                            ),
                          );
                        } else {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => BottomnavigationScreen(),
                            ),
                          );
                        }
                      }
                    } on FirebaseAuthException catch (e) {
                      CustomSnackbar().showCustomSnackbar(
                        context,
                        e.message ?? "Login Failed",
                        bgColor: Colors.red,
                      );
                    } catch (e) {
                      print("Error: $e");
                      CustomSnackbar().showCustomSnackbar(
                        context,
                        "An error occurred during login",
                        bgColor: Colors.red,
                      );
                    }
                  },
                  // onTap: () async {
                  //   if (emailController.text.trim().isEmpty ||
                  //       passwordController.text.trim().isEmpty) {
                  //     CustomSnackbar().showCustomSnackbar(
                  //       context,
                  //       "Enter Valid Data.",
                  //       bgColor: Colors.red,
                  //     );
                  //     return;
                  //   }

                  //   try {
                  //     final email = emailController.text.trim();
                  //     final password = passwordController.text.trim();

                  //     UserCredential userCredential = await _firebaseAuth
                  //         .signInWithEmailAndPassword(
                  //           email: email,
                  //           password: password,
                  //         );
                  //     DocumentSnapshot userDoc =
                  //         await FirebaseFirestore.instance
                  //             .collection('users')
                  //             .doc(userCredential.user!.uid)
                  //             .get();

                  //     // Prepare data to save locally
                  //     Map<String, dynamic> userData = {
                  //       'uid': userCredential.user!.uid,
                  //       'first_name': userDoc['first_name'] ?? '',
                  //       'last_name': userDoc['last_name'] ?? '',
                  //       'email': userDoc['email'] ?? email,
                  //       'role': userDoc['role'] ?? 'normal',
                  //       'loginFlag': true,
                  //     };

                  //     // Save in SharedPreferences
                  //     await userController.setSharedPrefData(userData);

                  //     // Show success snackbar
                  //     CustomSnackbar().showCustomSnackbar(
                  //       context,
                  //       "Login Successful",
                  //       bgColor: Colors.green,
                  //     );

                  //     // Save login details in shared preferences
                  //     userController.setSharedPrefData({
                  //       'email': email,
                  //       'password': password,
                  //       'loginFlag': true,
                  //     });

                  //     const superAdminEmail = "superadmin@gmail.com";

                  //     if (email == superAdminEmail) {
                  //       // Navigate to superadmin screen
                  //       Navigator.of(context).pushReplacement(
                  //         MaterialPageRoute(
                  //           builder: (_) => SuperAdminStationScreen(),
                  //         ),
                  //       );
                  //     } else {
                  //       // Fetch role from Firestore
                  //       DocumentSnapshot userDoc =
                  //           await FirebaseFirestore.instance
                  //               .collection('users')
                  //               .doc(userCredential.user!.uid)
                  //               .get();

                  //       String role = userDoc['role'] ?? 'normal';

                  //       if (role == 'stationAdmin') {
                  //         Navigator.of(context).pushReplacement(
                  //           MaterialPageRoute(
                  //             builder: (_) => StationAdminScreen(),
                  //           ),
                  //         );
                  //       } else {
                  //         Navigator.of(context).pushReplacement(
                  //           MaterialPageRoute(
                  //             builder: (_) => BottomnavigationScreen(),
                  //           ),
                  //         );
                  //       }
                  //     }
                  //   } on FirebaseAuthException catch (e) {
                  //     CustomSnackbar().showCustomSnackbar(
                  //       context,
                  //       e.message ?? "Login Failed",
                  //       bgColor: Colors.red,
                  //     );
                  //   }
                  // },

                  // onTap: () async {
                  //   if (emailController.text.trim().isNotEmpty &&
                  //       passwordController.text.trim().isNotEmpty) {
                  //     try {
                  //       final email = emailController.text.trim(); // save email
                  //       final password = passwordController.text.trim();

                  //       UserCredential userCredentialObj = await _firebaseAuth
                  //           .signInWithEmailAndPassword(
                  //             email: email,
                  //             password: password,
                  //           );

                  //       CustomSnackbar().showCustomSnackbar(
                  //         context,
                  //         "Login Successful",
                  //         bgColor: Colors.green,
                  //       );

                  //       Map<String, dynamic> data = {
                  //         'email': email,
                  //         'password': password,
                  //         'loginFlag': true,
                  //       };
                  //       userController.setSharedPrefData(data);

                  //       // ===== Check for Super Admin Email =====
                  //       const superAdminEmail =
                  //           "superadmin@gmail.com"; // your super admin email
                  //       if (userCredentialObj.user!.email == superAdminEmail) {

                  //         Navigator.of(context).pushReplacement(
                  //           MaterialPageRoute(
                  //             builder: (_) => SuperAdminStationScreen(),
                  //           ),
                  //         );
                  //       } else {
                  //         // Normal user navigation
                  //         Navigator.of(context).pushReplacement(
                  //           MaterialPageRoute(
                  //             builder: (_) => const BottomnavigationScreen(),
                  //           ),
                  //         );
                  //       }
                  //     } on FirebaseAuthException catch (error) {
                  //       CustomSnackbar().showCustomSnackbar(
                  //         context,
                  //         error.message!,
                  //         bgColor: Colors.red,
                  //       );
                  //     }
                  //   } else {
                  //     CustomSnackbar().showCustomSnackbar(
                  //       context,
                  //       "Enter Valid Data.",
                  //       bgColor: Colors.red,
                  //     );
                  //   }
                  // },
>>>>>>> 103ca37 (firestore admin side)
                  child: Container(
                    width: 350,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(23),
                        right: Radius.circular(23),
                      ),
                      gradient: LinearGradient(
                        colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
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
                    child: Align(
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

                SizedBox(height: 25),

                //Divider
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

                //add station
                // GestureDetector(
                //   onTap: () {
                //     Navigator.of(context).push(
                //       MaterialPageRoute(
                //         builder: (context) {
                //           return AddStationScreen();
                //         },
                //       ),
                //     );
                //   },
                //   child: Container(
                //     width: 350,
                //     height: 56,
                //     decoration: BoxDecoration(
                //       border: Border.all(color: const Color(0xFF2A2A35)),
                //       borderRadius: const BorderRadius.horizontal(
                //         left: Radius.circular(23),
                //         right: Radius.circular(23),
                //       ),
                //     ),

                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         SizedBox(width: 5),
                //         Text(
                //           "Add Station",
                //           style: TextStyle(
                //             color: Colors.white,
                //             fontSize: 14,
                //             fontFamily: "Arimo",
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),

                // SizedBox(height: 15),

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
                //add station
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
                        SizedBox(width: 5),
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
        ],
      ),
    );
  }
}
