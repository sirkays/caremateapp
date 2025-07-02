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
  final _formKey = GlobalKey<FormState>(); // Add this key for form validation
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
      if ((_confirmPwController.text.trim() == _pwController.text.trim()) && _fullNamelController.text.isNotEmpty) {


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
                (route) => false, // Remove all previous routes.
          );
        } catch (e) {
          setState(() {
            _isLoading = false;
          });
          messageAlert = e.toString().replaceFirst("Exception: ", "");
        }
      } else {
        messageAlert = "Password does not match";
      }
      if(messageAlert != ""){

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20), // Rounded corners
            ),
            backgroundColor: Colors.white,
            // Dialog background color
            title: Row(
              children: const [
                Icon(Icons.info, color: Colors.blue),
                // Icon for the dialog title
                SizedBox(width: 8),
                Text(
                  "Information",
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            content: Text(
              messageAlert,
              // Remove "Exception: "
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, // Button background color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text("OK"),
              ),
            ],
          ),
        );
      }

    }
  }

  @override
  Widget build(BuildContext context) {
    String textContent = "Create Account to Check CareGivers";
    if (widget.role == "giver") {
      textContent = "Create Account to become a CareGiver";
    }
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 30,
            bottom: MediaQuery.of(context).padding.bottom + 16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Image.asset(
                  AppTheme.isLightTheme ? ConstanceData.s4 : ConstanceData.ds4,
                  height: 25,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Text("Step 2 of 2",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 14,
                              )),
                      SizedBox(
                        height: 20,
                      ),
                      Text(textContent,
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(
                        height: 20,
                      ),
                      Text(
                          "Create a free account to see caregivers \nwho meet you needs or become one.",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                              )),
                      SizedBox(
                        height: 40,
                      ),
                      Text(
                        "",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor),
                      ),
                      Text(
                        "",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 12,
                            color: Theme.of(context).disabledColor),
                      ),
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
                      SizedBox(
                        height: 20,
                      ),
                      Text(
                        "",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor),
                      ),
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
                      SizedBox(
                        height: 20,
                      ),
                      Text(
                        "",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor),
                      ),
                      MyPasswordField(
                        controller: _pwController,
                        hintText: "Password",
                        isPasswordField: true,
                        // Set to true to enable the eye icon toggle functionality
                        click: () {},
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Password is required";
                          }
                          return null;
                        },
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      MyPasswordField(
                        controller: _confirmPwController,
                        hintText: "Confirm Password",
                        isPasswordField: true,
                        // Set to true to enable the eye icon toggle functionality
                        click: () {},
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Confirm Password is required";
                          }
                          return null;
                        },
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      MyButton(
                        btnName: "Sign Up",
                        isLoading: _isLoading,
                        click: () => register(context),
                      )
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "By signing up, you agree to Caren’s",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12, color: Theme.of(context).disabledColor),
                  ),
                ],
              ),
              SizedBox(
                height: 5,
              ),

              InkWell(
                onTap: () {
                  _launchURL('https://caremateapp.com/#privacy_policy');
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Term of Service and Privacy Policy",
                        style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12, color: Theme.of(context).primaryColor)),
                  ],
                )
              ),
              SizedBox(
                height: 20,
              ),
            ],
          ),
      ),
    );
  }
}
