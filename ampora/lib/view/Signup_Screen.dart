import 'dart:io';
import 'dart:ui';
import 'package:ampora/view/Login_Screen.dart';
import 'package:ampora/controller/user_controller.dart'; // Import your controller
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'Home_Screen.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserController _userController = UserController(); // Add controller
  final _formKey = GlobalKey<FormState>();

  bool _isUploading = false;

  // Controllers
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // FocusNodes for border effect
  final FocusNode firstNameFocus = FocusNode();
  final FocusNode lastNameFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode dobFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();

  bool _acceptedTerms = false;
  bool _obscurePassword = true;
  File? _profileImage;

  Future<void> _pickProfileImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white),
                title: const Text(
                  "Take Photo",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                  );
                  if (picked != null) {
                    setState(() => _profileImage = File(picked.path));
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text(
                  "Choose from Gallery",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                  );
                  if (picked != null) {
                    setState(() => _profileImage = File(picked.path));
                  }
                },
              ),
            ],
          ),
    );
  }

  Future<void> _signUpUser({String role = "normal"}) async {
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "You must accept the Privacy Policy and Data Processing Agreement.",
          ),
        ),
      );
      return;
    }

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (!_formKey.currentState!.validate()) return;

    if (!email.endsWith("@gmail.com")) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Only Gmail addresses are allowed!")),
      );
      return;
    }

    // Show loading indicator
    setState(() => _isUploading = true);

    try {
      // 1. Create user in Firebase Auth
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

          await userCredential.user!.updateDisplayName(
            "${firstNameController.text.trim()} ${lastNameController.text.trim()}"
          );
          await userCredential.user!.reload(); 


      String uid = userCredential.user!.uid;

      // 2. Upload profile image if exists using UserController
      String? profileImageUrl;
      if (_profileImage != null) {
        profileImageUrl = await _userController.uploadProfileImage(
          uid: uid,
          selectedFile: _profileImage!,
        );
      }

      // 3. Save additional info to Firestore
      await _firestore.collection("users").doc(uid).set({
        "first_name": firstNameController.text.trim(),
        "last_name": lastNameController.text.trim(),
        "phone": phoneController.text.trim(),
        "dob": dobController.text.trim(),
        "email": email,
        "role": role,
        "profile_image_url": profileImageUrl ?? "",
        "sessions": 0,
        "swaps": 0,
        "coins": 0,
        "created_at": FieldValue.serverTimestamp(),
      });

      // 4. Save to SharedPreferences using UserController
      await _userController.setSharedPrefData({
        'email': email,
        'password': password,
        'uid': uid,
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'role': role,
        'profile_image_url': profileImageUrl ?? "",
        'loginFlag': false, // Not logged in yet, just signed up
        'sessions': 0,
        'swaps': 0,
        'coins': 0,
      });

      setState(() => _isUploading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully!")),
      );

      // Navigate to login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? "Signup failed")));
    } catch (e) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Widget _buildTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool isPassword = false,
    bool readOnly = false,
    VoidCallback? onTap,
    FocusNode? focusNode,
  }) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(23)),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        readOnly: readOnly,
        onTap: onTap,
        focusNode: focusNode,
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
                    onPressed:
                        () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                  )
                  : null,
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFFC4C4C4),
            fontSize: 14,
            fontFamily: "Arimo",
          ),
          filled: true,
          fillColor: const Color(0xFF1A1A1F),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(23),
            borderSide: BorderSide(
              color: const Color(0xFF9B5DE5).withOpacity(0.35),
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(23),
            borderSide: const BorderSide(color: Color(0xFF9B5DE5), width: 2),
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
          Container(color: const Color(0xFF0C0C0E)),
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
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: 24,
                right: 24,
                top: 1,
                bottom: 30,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      "Create Account",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontFamily: "Arimo",
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Profile photo
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: const Color(0xFF1A1A1F),
                          backgroundImage:
                              _profileImage != null
                                  ? FileImage(_profileImage!)
                                  : null,
                          child:
                              _profileImage == null
                                  ? const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 40,
                                  )
                                  : null,
                        ),
                        GestureDetector(
                          onTap: _pickProfileImage,
                          child: Container(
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            hint: "First Name",
                            icon: Icons.person,
                            controller: firstNameController,
                            focusNode: firstNameFocus,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            hint: "Last Name",
                            icon: Icons.person_outline,
                            controller: lastNameController,
                            focusNode: lastNameFocus,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      hint: "Phone Number",
                      icon: Icons.phone,
                      controller: phoneController,
                      focusNode: phoneFocus,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      hint: "Date of Birth",
                      icon: Icons.calendar_today,
                      controller: dobController,
                      readOnly: true,
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2000),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (pickedDate != null) {
                          setState(() {
                            dobController.text =
                                "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                          });
                        }
                      },
                      focusNode: dobFocus,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      hint: "Email",
                      icon: Icons.email,
                      controller: emailController,
                      focusNode: emailFocus,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      hint: "Password",
                      icon: Icons.lock,
                      controller: passwordController,
                      isPassword: true,
                      focusNode: passwordFocus,
                    ),
                    const SizedBox(height: 10),
                    // Terms
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap:
                              () => setState(
                                () => _acceptedTerms = !_acceptedTerms,
                              ),
                          child: Container(
                            width: 17,
                            height: 17,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: const Color(0xFF9B5DE5),
                                width: 2,
                              ),
                              color:
                                  _acceptedTerms
                                      ? const Color(0xFF9B5DE5)
                                      : Colors.transparent,
                            ),
                            child:
                                _acceptedTerms
                                    ? const Icon(
                                      Icons.check,
                                      size: 13,
                                      color: Colors.white,
                                    )
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFC4C4C4),
                              ),
                              children: [
                                const TextSpan(
                                  text:
                                      "I accept Ampora's use of my data for the service and everything else described in the ",
                                ),
                                TextSpan(
                                  text: "Privacy Policy",
                                  style: const TextStyle(
                                    color: Color(0xFF9B5DE5),
                                  ),
                                ),
                                const TextSpan(text: " and "),
                                TextSpan(
                                  text: "Data Processing Agreement",
                                  style: const TextStyle(
                                    color: Color(0xFF9B5DE5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _isUploading ? null : _signUpUser,
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(23),
                            right: Radius.circular(23),
                          ),
                          gradient: LinearGradient(
                            colors:
                                _isUploading
                                    ? [Colors.grey, Colors.grey]
                                    : [Color(0xFF9B5DE5), Color(0xFFA259FF)],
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
                        child: Center(
                          child:
                              _isUploading
                                  ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                  : const Align(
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
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Already have an account? ",
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Log in",
                            style: TextStyle(
                              color: Color(0xFF9B5DE5),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
