// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textFiealds.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/auth/email_verification.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Widget/password.dart';

class SignUpStep3Screen extends StatefulWidget {
  final String role;

  const SignUpStep3Screen({
    super.key,
    required this.role,
  });

  @override
  State<SignUpStep3Screen> createState() => _SignUpStep3ScreenState();
}

class _SignUpStep3ScreenState extends State<SignUpStep3Screen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNamelController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();
  final TextEditingController _confirmPwController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNamelController.dispose();
    _emailController.dispose();
    _pwController.dispose();
    _confirmPwController.dispose();
    super.dispose();
  }

  Future<void> _launchURL(String link) async {
    final Uri url = Uri.parse(link);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  void register(BuildContext context) async {
    final auth = AuthService();

    if (_formKey.currentState!.validate()) {
      String messageAlert = "";
      bool isError = false;

      if (_confirmPwController.text.trim() != _pwController.text.trim()) {
        messageAlert = "The passwords you entered do not match. Please check and try again.";
        isError = true;
      } else if (_fullNamelController.text.trim().isEmpty) {
        messageAlert = "Please enter your full name to continue.";
        isError = true;
      }

      if (isError) {
        _showErrorDialog(context, "Registration Issue", messageAlert);
        return;
      }

      try {
        setState(() {
          _isLoading = true;
        });
        await auth.signUpWithEmailPassword(
          _emailController.text.trim(),
          _pwController.text.trim(),
          _fullNamelController.text.trim(),
          widget.role,
        );

        auth.setUserOnlineStatusRealtimeDB();

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => EmailVerification()),
          (route) => false,
        );
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        String errorMessage = e.toString().replaceFirst("Exception: ", "");
        if (errorMessage.contains('email-already-in-use')) {
          errorMessage = "This email is already registered. Please try logging in instead.";
        } else if (errorMessage.contains('weak-password')) {
          errorMessage = "Your password is too weak. Please use a stronger password.";
        }
        _showErrorDialog(context, "Sign Up Failed", errorMessage);
      }
    }
  }

  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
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
                  title,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ) ??
                      const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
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
      ),
    );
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
            top: MediaQuery.of(context).padding.top + 30,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: _signUpFormContent(false),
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
                  AppTheme.isLightTheme ? ConstanceData.ob3 : ConstanceData.dob3,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        // Right side Form
        Expanded(
          flex: 1,
          child: Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 500),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 40),
                  child: _signUpFormContent(true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _signUpFormContent(bool isTablet) {
    String textContent = "Create Account to Check CareGivers";
    if (widget.role == "giver") {
      textContent = "Create Account to become a CareGiver";
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Image.asset(
              AppTheme.isLightTheme ? ConstanceData.s4 : ConstanceData.ds4,
              height: isTablet ? 35 : 25,
            ),
          ),
          SizedBox(height: isTablet ? 40 : 20),
          Text("Step 2 of 2",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: isTablet ? 16 : 14,
                  )),
          SizedBox(height: isTablet ? 20 : 10),
          Text(textContent,
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: isTablet ? 24 : 18, fontWeight: FontWeight.bold)),
          SizedBox(height: isTablet ? 20 : 10),
          Text(
              "Create a free account to see caregivers \nwho meet you needs or become one.",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: isTablet ? 14 : 12,
                  )),
          SizedBox(height: isTablet ? 40 : 30),
          MyTextField(
            controller: _fullNamelController,
            hintText: "Enter Full Name",
            click: () {},
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Full Name is required";
              }
              return null;
            },
          ),
          SizedBox(height: isTablet ? 25 : 20),
          MyTextField(
            controller: _emailController,
            hintText: "Enter email",
            click: () {},
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Email is required";
              }
              return null;
            },
          ),
          SizedBox(height: isTablet ? 25 : 20),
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
          SizedBox(height: isTablet ? 25 : 20),
          MyPasswordField(
            controller: _confirmPwController,
            hintText: "Confirm Password",
            isPasswordField: true,
            click: () {},
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Confirm Password is required";
              }
              return null;
            },
          ),
          SizedBox(height: isTablet ? 40 : 30),
          MyButton(
            btnName: "Sign Up",
            isLoading: _isLoading,
            click: () => register(context),
          ),
          SizedBox(height: isTablet ? 40 : 20),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "By signing up, you agree to Caren’s",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: isTablet ? 13 : 12, color: Theme.of(context).disabledColor),
                  ),
                ],
              ),
              SizedBox(height: 5),
              InkWell(
                  onTap: () {
                    _launchURL('https://caremateapp.com/#privacy_policy');
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Term of Service and Privacy Policy",
                          style: Theme.of(context).textTheme.displayLarge!.copyWith(
                              fontSize: isTablet ? 13 : 12, color: Theme.of(context).primaryColor)),
                    ],
                  )),
            ],
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
