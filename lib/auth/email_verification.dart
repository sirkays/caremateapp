import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Widget/custompwd.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/auth/05_login.dart';
import 'package:caremate/auth/13_sign_up_success.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/utils/utility.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class EmailVerification extends StatefulWidget {
  const EmailVerification({super.key});

  @override
  State<EmailVerification> createState() => _EmailVerificationState();
}

class _EmailVerificationState extends State<EmailVerification> {
  bool _isResendButtonEnabled = false;
  bool isEmailVerified = false;
  late Timer timer;
  final AuthService _authService = AuthService();

  String _statusMessage = "A verification link has been sent to your email.";

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => checkEmailVerified(),
    );
    User? user = _authService.getCurrentUser();
    isEmailVerified = user!.emailVerified;

    if (isEmailVerified) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SignUpSuccessScreen(),
        ),
      );
    } else {
      _sendVerificationEmail();
    }
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void checkEmailVerified() {
    User? user = _authService.getCurrentUser();
    user!.reload();
    isEmailVerified = user.emailVerified;

    if (isEmailVerified) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SignUpSuccessScreen(),
        ),
      );
    }
  }

  Future<void> _sendVerificationEmail() async {
    User? user = _authService.getCurrentUser();
    isEmailVerified = user!.emailVerified;

    setState(() {
      _statusMessage = "A verification link has been sent to your email.";
      _isResendButtonEnabled = false;
    });
    try {
      await user.sendEmailVerification();
    } catch (e) {
      if (mounted) {
        Utils.showSnackBar(context, e.toString());
      }
    }

    // Start the 15-second cooldown for the resend button
    _startResendCooldown();
  }

  void _startResendCooldown() {
    Timer(const Duration(seconds: 60), () {
      setState(() {
        _isResendButtonEnabled = true;
      });
    });
  }

  void _showChangeEmailPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController emailController = TextEditingController();
        final TextEditingController passwordController =
            TextEditingController();
        bool isLoading = false;
        bool verificationSuccess = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Change Email"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MyTextCustomField(
                    height: 55.0,
                    controller: emailController,
                    click: () {},
                    labelText: 'New Email',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter new email.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  PasswordCustomField(
                    height: 50.0,
                    controller: passwordController,
                    click: () {},
                    labelText: 'Password',
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.black,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          String newEmail = emailController.text.trim();
                          String password = passwordController.text.trim();
                          if (newEmail.isNotEmpty && password.isNotEmpty) {
                            setState(() {
                              isLoading = true;
                            });
                            User? user = _authService.getCurrentUser();
                            if (user != null) {
                              try {
                                bool emailExists = await _authService
                                    .checkIfEmailExists(newEmail);
                                if (emailExists) {
                                  if (mounted) {
                                    Utils.showSnackBar(
                                        context, "Email already exists.");
                                  }
                                } else {
                                  await _authService.updateEmail(newEmail,
                                      user.email!, user.uid, password);
                                  if (mounted) {
                                    Utils.showSnackBar(
                                      context,
                                      "Verification link has been sent.",
                                      backgroundColor: Colors.lightGreen,
                                    );
                                    verificationSuccess = true;
                                  }
                                }
                                Navigator.of(context).pop();

                                if (verificationSuccess) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const LoginScreen()),
                                    (route) =>
                                        false, // Remove all previous routes.
                                  );
                                }
                              } catch (error) {
                                if (mounted) {
                                  Utils.showSnackBar(context, error.toString());
                                }
                              } finally {
                                setState(() {
                                  isLoading = false;
                                });
                              }
                            } else {
                              setState(() {
                                isLoading = false;
                              });
                              Utils.showSnackBar(
                                  context, "User not logged in.");
                            }
                          } else {
                            Utils.showSnackBar(
                                context, "Please fill in all fields.");
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF53C4FE),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.0,
                          ),
                        )
                      : const Text("Change Email"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        // Wrap everything in a scrollable widget
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 30),
                Image.asset(
                  ConstanceData
                      .verification_needed, // Replace with your image path
                  width: 300,
                  height: 300,
                ),
                const SizedBox(height: 20),
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed:
                      _isResendButtonEnabled ? _sendVerificationEmail : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isResendButtonEnabled
                        ? const Color(0xFF53C4FE)
                        : Colors.grey,
                  ),
                  child: const Text("Resend Verification Email"),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _showChangeEmailPopup,
                  style: ButtonStyle(
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                  ),
                  child: const Text(
                    'Change email',
                    style: TextStyle(
                      color: Color(0xFF53C4FE),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                TextButton(
                  onPressed: () => {
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        )),
                  },
                  style: ButtonStyle(
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                  ),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(
                      color: Color(0xFF53C4FE),
                      decoration: TextDecoration.underline,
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
}
