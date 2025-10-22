import 'package:ampora/view/BottomNavigation_Screen.dart';
import 'package:ampora/view/Signup_Screen.dart';
import 'package:ampora/view/custom_snackbar.dart';
import 'package:ampora/view/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'dart:ui';
// Import your SignUpPage here

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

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
                    if(emailController.text.trim().isNotEmpty &&
                    passwordController.text.trim().isNotEmpty) {
                      try {
                      UserCredential userCredentialObj = await _firebaseAuth.signInWithEmailAndPassword (
                        email: emailController.text,
                        password: passwordController.text,
                      );
                      CustomSnackbar().showCustomSnackbar (
                        context,
                        "Login Successful",
                        bgColor: Colors.green,
                      );

                      emailController.clear();
                      passwordController.clear();
                      Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const BottomnavigationScreen()),
                    );

                    } on FirebaseAuthException catch (error) {
                      CustomSnackbar().showCustomSnackbar(context,
                      error.message!,
                      bgColor: Colors.red,
                      );
                    } 
                  } else {
                    CustomSnackbar().showCustomSnackbar(context, 
                    "Enter Valid Data.",
                    bgColor: Colors.red,
                    );
                  }
                  },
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

                //Google Sign In Button
                Container(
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
                        Icons.g_mobiledata_rounded,

                        color: Colors.white,
                        size: 30,
                      ),

                      SizedBox(width: 5),
                      Text(
                        "Continue with Google",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontFamily: "Arimo",
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15),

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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
