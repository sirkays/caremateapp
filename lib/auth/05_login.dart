// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textFiealds.dart';
import 'package:caremate/Widget/password.dart';
import 'package:caremate/auth/09_sign_up_step_1_care_type.dart';
import 'package:caremate/auth/auth_gate.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/auth/email_verification.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool isEmailVerified = false;

  @override
  void dispose() {
    _emailController.dispose();
    _pwController.dispose();
    super.dispose();
  }

  void login(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          _isLoading = true;
        });
        await _authService.signInWithEmailPassword(
          _emailController.text.trim(),
          _pwController.text.trim(),
        );
        User? user = _authService.getCurrentUser();
        isEmailVerified = user!.emailVerified;
        if (isEmailVerified) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => AuthGate()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => EmailVerification()),
            (route) => false,
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        String errorMessage = e.toString().replaceFirst("Exception: ", "");
        if (errorMessage.contains('invalid-credential') ||
            errorMessage.toLowerCase().contains('invalid')) {
          errorMessage =
              "The email or password you entered is incorrect. Please try again.";
        } else if (errorMessage.contains('user-not-found')) {
          errorMessage = "No account found for this email address.";
        } else if (errorMessage.contains('network-request-failed')) {
          errorMessage = "Please check your internet connection and try again.";
        }

        showDialog(
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10.0,
                    offset: Offset(0.0, 10.0),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Login Failed",
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ) ??
                        const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).disabledColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF53C4FE),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Try Again",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      body: isTablet ? _buildTabletView() : _buildMobileView(),
    );
  }

  Widget _buildMobileView() {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 60,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: _loginForm(false),
      ),
    );
  }

  Widget _buildTabletView() {
    return Row(
      children: [
        // Left side Image
        Expanded(
          flex: 1,
          child: Container(
            color: Theme.of(context).primaryColor.withOpacity(0.05),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40.0),
                child: Image.asset(
                  AppTheme.isLightTheme ? ConstanceData.ob1 : ConstanceData.dob1,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        // Right side Form
        Expanded(
          flex: 1,
          child: Align(
            alignment: Alignment.center,
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 40),
                  child: _loginForm(true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _loginForm(bool isTablet) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Push the form down slightly more on tablet
          if (isTablet) SizedBox(height: 40),
          Image.asset(
            ConstanceData.logo2,
            height: isTablet ? 120 : 100,
          ),
          SizedBox(height: isTablet ? 30 : 20),
          Text("Welcome back, Login to account.",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: isTablet ? 16 : 14,
                  )),
          SizedBox(height: isTablet ? 60 : 40),
          
          MyTextField(
            controller: _emailController,
            hintText: "Email",
            click: () {},
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Email is required";
              }
              return null;
            },
          ),
          SizedBox(height: isTablet ? 30 : 20),
          MyPasswordField(
            controller: _pwController,
            hintText: "Password",
            isPasswordField: true,
            click: () {},
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Password is required";
              }
              return null;
            },
          ),
          SizedBox(height: isTablet ? 40 : 30),
          MyButton(
            btnName: "Log In",
            backGroundColor: 0xFF53C4FE,
            color: Colors.white,
            isLoading: _isLoading,
            click: () => login(context),
          ),
          
          SizedBox(height: isTablet ? 50 : 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 14, color: Theme.of(context).disabledColor),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SignUpStep1Screen(),
                    ),
                  );
                },
                child: Text(" Sign up",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 14, color: Theme.of(context).primaryColor)),
              )
            ],
          ),
          if (isTablet) SizedBox(height: 40),
        ],
      ),
    );
  }
}
