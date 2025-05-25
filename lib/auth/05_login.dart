// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/pageview.dart';
import 'package:caremate/Widget/textFiealds.dart';
import 'package:caremate/Widget/password.dart';
import 'package:caremate/auth/06_forget_password.dart';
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
  final _formKey = GlobalKey<FormState>(); // Add this key for form validation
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
      final authService = AuthService();

      try {
        setState(() {
          _isLoading = true;
        });
        await authService.signInWithEmailPassword(
          _emailController.text.trim(),
          _pwController.text.trim(),
        );
        User? user = _authService.getCurrentUser();
        isEmailVerified = user!.emailVerified;
        if (isEmailVerified) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => AuthGate()),
                (route) => false, // Remove all previous routes.
          );
        }else{
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => EmailVerification()),
                (route) => false, // Remove all previous routes.
          );
        }

      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20), // Rounded corners
            ),
            backgroundColor: Colors.white, // Dialog background color
            title: Row(
              children: const [
                Icon(Icons.info, color: Colors.blue), // Icon for the dialog title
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
              e.toString().replaceFirst("Exception: ", ""), // Remove "Exception: "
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
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery
                .of(context)
                .padding
                .top + 60,
            bottom: MediaQuery
                .of(context)
                .padding
                .bottom + 16),

          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  AppTheme.isLightTheme
                      ? ConstanceData.logo2
                      : ConstanceData.logo2,
                  height: 100,
                ),
                SizedBox(
                  height: 20,
                ),
                Text("Welcome back, Login to account.",
                    style: Theme
                        .of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(
                      fontSize: 14,
                    )),
                SizedBox(
                  height: 40,
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [

                      MyTextField(controller: _emailController,
                          hintText: "Email",
                          click: () {},
                        validator: (value){
                          if (value == null || value.trim().isEmpty) {
                            return "Email is required";
                          }
                          return null;
                        },

                      ),
                      SizedBox(
                        height: 20,
                      ),
                      MyPasswordField(
                        controller: _pwController,
                        hintText: "Password",
                        isPasswordField: true, // Set to true to enable the eye icon toggle functionality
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
                      /*InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Forget Password?",
                              style: Theme
                                  .of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                  fontSize: 14,
                                  color: Theme
                                      .of(context)
                                      .disabledColor),
                            ),
                          ],
                        ),
                      ),*/
                      SizedBox(
                        height: 20,
                      ),
                      MyButton(
                        btnName: "Log In",
                        backGroundColor: 0xFF53C4FE,
                        color: Colors.white,
                        isLoading:_isLoading,
                        click: () => login(context),
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      /*Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "or",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 12,
                              color: Theme.of(context).disabledColor),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 30,
                    ),

                    // Commenting out the Login with Facebook button
                    Container(
                      height: 45,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.isLightTheme
                            ? Colors.white
                            : HexColor("#3A3A3C"),
                        border: Border.all(
                          color: AppTheme.isLightTheme
                              ? Theme.of(context).primaryColor
                              : HexColor("#3A3A3C"),
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.s2
                                  : ConstanceData.ds2,
                              height: 30,
                            ),
                            Text(
                              "Login with Facebook",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                            ),
                            SizedBox(
                              width: 30,
                            )
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    // Commenting out the Login with Twitter button
                    Container(
                      height: 45,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.isLightTheme
                            ? Colors.white
                            : HexColor("#3A3A3C"),
                        border: Border.all(
                          color: AppTheme.isLightTheme
                              ? Theme.of(context).primaryColor
                              : HexColor("#3A3A3C"),
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.s3
                                  : ConstanceData.ds3,
                              height: 30,
                            ),
                            Text(
                              "Login with Twitter",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                            ),
                            SizedBox(
                              width: 30,
                            )
                          ],
                        ),
                      ),
                    ),
                    */
                      SizedBox(
                        height: 20,
                      )
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: Theme
                          .of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(
                          fontSize: 14, color: Theme
                          .of(context)
                          .disabledColor),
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
                          style: Theme
                              .of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 14,
                              color: Theme
                                  .of(context)
                                  .primaryColor)),
                    )
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),


      ),
    );
  }
}
