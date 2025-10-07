import 'package:flutter/material.dart';
import 'dart:ui';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _obscurePassword = true;

  // Focus states
  bool _firstNameFocused = false;
  bool _lastNameFocused = false;
  bool _phoneFocused = false;
  bool _dobFocused = false;
  bool _usernameFocused = false;
  bool _passwordFocused = false;

  // Reusable TextField
  Widget _buildTextField({
    required String hint,
    required IconData icon,
    required bool focused,
    required Function(bool) onFocusChange,
    bool isPassword = false,
  }) {
    return Focus(
      onFocusChange: onFocusChange,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1F),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(23),
            right: Radius.circular(23),
          ),
          border: Border.all(
            color:
                focused
                    ? const Color(0xFF9B5DE5)
                    : const Color(0xFF9B5DE5).withOpacity(0.35),
            width: 1.5,
          ),
          boxShadow:
              focused
                  ? [
                    BoxShadow(
                      color: const Color(0xFF9B5DE5).withOpacity(0.6),
                      blurRadius: 12,
                      spreadRadius: 3,
                    ),
                  ]
                  : [],
        ),
        child: TextField(
          obscureText: isPassword ? _obscurePassword : false,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontFamily: "Arimo",
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF9B5DE5), size: 20),
            suffixIcon:
                isPassword
                    ? IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: const Color(0xFF9B5DE5),
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    )
                    : null,
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFC4C4C4),
              fontSize: 14,
              fontFamily: "Arimo",
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 🔹 Dark Background
          Container(color: const Color(0xFF0C0C0E)),

          // 🔹 Center Blurred Gradient (same as login)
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

          // 🔹 Main Content (FIXED)
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ✅ Title
                  const Text(
                    "Create Account",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontFamily: "Arimo",
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // ✅ Profile Photo
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage(
                          "assets/images/download.jpg",
                        ),
                        backgroundColor: Colors.transparent,
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF9B5DE5),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: const Icon(
                          Icons.edit,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // ✅ First + Last Name
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          hint: "First Name",
                          icon: Icons.person,
                          focused: _firstNameFocused,
                          onFocusChange: (val) {
                            setState(() => _firstNameFocused = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          hint: "Last Name",
                          icon: Icons.person_outline,
                          focused: _lastNameFocused,
                          onFocusChange: (val) {
                            setState(() => _lastNameFocused = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ✅ Phone
                  _buildTextField(
                    hint: "Phone Number",
                    icon: Icons.phone,
                    focused: _phoneFocused,
                    onFocusChange: (val) {
                      setState(() => _phoneFocused = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // ✅ DOB
                  _buildTextField(
                    hint: "Date of Birth",
                    icon: Icons.calendar_today,
                    focused: _dobFocused,
                    onFocusChange: (val) {
                      setState(() => _dobFocused = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // ✅ Username
                  _buildTextField(
                    hint: "Email",
                    icon: Icons.account_circle,
                    focused: _usernameFocused,
                    onFocusChange: (val) {
                      setState(() => _usernameFocused = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // ✅ Password
                  _buildTextField(
                    hint: "Password",
                    icon: Icons.lock,
                    isPassword: true,
                    focused: _passwordFocused,
                    onFocusChange: (val) {
                      setState(() => _passwordFocused = val);
                    },
                  ),

                  const SizedBox(height: 25),

                  // ✅ Sign Up Button (same style as Login)
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(23),
                        right: Radius.circular(23),
                      ),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF9B5DE5).withOpacity(0.7),
                          blurRadius: 16,
                          spreadRadius: 3,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 20),
                        child: Text(
                          "SIGN UP",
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

                  const SizedBox(height: 20),

                  // ✅ Back to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        "Already have an account? ",
                        style: TextStyle(
                          color: Color(0xFFC4C4C4),
                          fontSize: 12,
                          fontFamily: "Arimo",
                        ),
                      ),
                      Text(
                        "Login",
                        style: TextStyle(
                          color: Color(0xFF9B5DE5),
                          fontSize: 12,
                          fontFamily: "Arimo",
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
