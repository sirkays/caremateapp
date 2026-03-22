// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:flutter/material.dart';
import 'sign_up.dart';

class SignUpStep1Screen extends StatefulWidget {
  const SignUpStep1Screen({super.key});

  @override
  State<SignUpStep1Screen> createState() => _SignUpStep1ScreenState();
}

class _SignUpStep1ScreenState extends State<SignUpStep1Screen> {
  String choice = "giver";

  void setChoice(String setChoice) {
    setState(() {
      choice = setChoice;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      body: isTablet ? _buildTabletView() : _buildMobileView(),
    );
  }

  Widget _buildMobileView() {
    return Padding(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: MediaQuery.of(context).padding.top + 30,
          bottom: MediaQuery.of(context).padding.bottom + 16),
      child: _signUpContent(false),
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
                  AppTheme.isLightTheme ? ConstanceData.ob2 : ConstanceData.dob2,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        // Right side Content
        Expanded(
          flex: 1,
          child: Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 500),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
                  child: _signUpContent(true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _signUpContent(bool isTablet) {
    return Column(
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
        Text("Step 1 of 2",
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: isTablet ? 16 : 14,
                )),
        SizedBox(height: 10),
        Text("Are you a care giver or want to hire one?",
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: isTablet ? 26 : 20,
                  fontWeight: FontWeight.bold,
                )),
        SizedBox(height: isTablet ? 60 : 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            com(
                AppTheme.isLightTheme
                    ? ConstanceData.caregiver
                    : ConstanceData.caregiver,
                "Care Giver",
                "giver",
                isTablet),
            com(
                AppTheme.isLightTheme
                    ? ConstanceData.hire_one
                    : ConstanceData.hire_one,
                "Hire One",
                "hire",
                isTablet),
          ],
        ),
        SizedBox(height: isTablet ? 60 : 40),
      ],
    );
  }

  Widget com(String img, String tex, String userRole, bool isTablet) {
    double size = isTablet ? 160 : 100;
    double imgSize = isTablet ? 140 : 90;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SignUpStep3Screen(role: userRole),
          ),
        );
      },
      child: Column(
        children: [
          Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              color: AppTheme.isLightTheme
                  ? HexColor("#ffffff")
                  : HexColor("#2C2C2E"),
              borderRadius: BorderRadius.all(Radius.circular(isTablet ? 40 : 30)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                )
              ],
            ),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(isTablet ? 35 : 25),
                child: Image.asset(
                  img,
                  height: imgSize,
                  width: imgSize,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SizedBox(height: 15),
          Text(
            tex,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: isTablet ? 18 : 16,
                  color: Theme.of(context).disabledColor,
                  fontWeight: isTablet ? FontWeight.bold : FontWeight.normal,
                ),
          ),
        ],
      ),
    );
  }
}
