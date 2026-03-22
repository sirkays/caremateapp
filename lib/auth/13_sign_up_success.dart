// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/auth/auth_gate.dart';
import 'package:flutter/material.dart';

class SignUpSuccessScreen extends StatefulWidget {
  const SignUpSuccessScreen({super.key});

  @override
  State<SignUpSuccessScreen> createState() => _SignUpSuccessScreenState();
}

class _SignUpSuccessScreenState extends State<SignUpSuccessScreen> {
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isTablet ? 500 : double.infinity),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Logo/Illustration
              Positioned(
                top: isTablet ? 100 : 80,
                child: Image.asset(
                  AppTheme.isLightTheme ? ConstanceData.logo : ConstanceData.ds17,
                  fit: BoxFit.contain,
                  width: isTablet ? 300 : screenWidth * 0.8,
                  height: isTablet ? 300 : 250,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: isTablet ? 350 : 300,
                    ),
                    Text(
                      "Welcome to CareMate!",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: isTablet ? 24 : 18,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Finding the right care comes from making the \nright connections.",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: isTablet ? 14 : 12,
                          ),
                    ),
                    SizedBox(
                      height: isTablet ? 60 : 40,
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AuthGate(),
                          ),
                          (route) => false,
                        );
                      },
                      child: Container(
                        height: isTablet ? 50 : 40,
                        width: isTablet ? 250 : 200,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Colors.white
                              : HexColor("#3A3A3C"),
                          border: Border.all(
                            color: AppTheme.isLightTheme
                                ? Theme.of(context).primaryColor
                                : HexColor("#3A3A3C"),
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        child: Center(
                          child: Text(
                            "See your dashboard",
                            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  fontSize: isTablet ? 14 : 12,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
