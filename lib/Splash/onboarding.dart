// ignore_for_file: prefer_const_constructors, deprecated_member_use, sized_box_for_whitespace, unused_field

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/auth/05_login.dart';
import 'package:caremate/auth/09_sign_up_step_1_care_type.dart';
import 'package:flutter/material.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({Key? key}) : super(key: key);

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  int pageNumber = 0;

  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 600;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isTablet ? 600 : screenWidth),
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (value) {
                    setState(() {
                      pageNumber = value;
                    });
                  },
                  children: [
                    onBoardin1(isTablet),
                    onBoardin2(isTablet),
                    onBoardin3(isTablet),
                  ],
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 4,
                    backgroundColor: pageNumber == 0
                        ? Theme.of(context).primaryColor
                        : HexColor("#D9E6FD"),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  CircleAvatar(
                    radius: 4,
                    backgroundColor: pageNumber == 1
                        ? Theme.of(context).primaryColor
                        : HexColor("#D9E6FD"),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  CircleAvatar(
                    radius: 4,
                    backgroundColor: pageNumber == 2
                        ? Theme.of(context).primaryColor
                        : HexColor("#D9E6FD"),
                  )
                ],
              ),
              SizedBox(
                height: 20,
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: MediaQuery.of(context).padding.bottom + 16),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LoginScreen(),
                                  ),
                                );
                              },
                              child: Container(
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
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(10)),
                                ),
                                child: Center(
                                  child: Text(
                                    "Log In",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.isLightTheme
                                              ? Theme.of(context).primaryColor
                                              : Colors.white,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 15,
                          ),
                          Expanded(
                              child: MyButton(
                                  btnName: "Sign Up",
                                  click: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => SignUpStep1Screen(),
                                      ),
                                    );
                                  }))
                        ],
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

  Widget onBoardin1(bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: MediaQuery.of(context).padding.top + (isTablet ? 40 : 60),
          bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Find the right trusted \ncaregiver for your family",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: isTablet ? 24 : 18,
                  )),
          SizedBox(
            height: isTablet ? 30 : 40,
          ),
          Expanded(
            child: Center(
              child: Image.asset(
                AppTheme.isLightTheme ? ConstanceData.ob1 : ConstanceData.dob1,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget onBoardin2(bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: MediaQuery.of(context).padding.top + (isTablet ? 40 : 60),
          bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Share your needs by \ncreating a job post",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: isTablet ? 24 : 18,
                  )),
          SizedBox(
            height: isTablet ? 30 : 40,
          ),
          Expanded(
            child: Center(
              child: Image.asset(
                AppTheme.isLightTheme ? ConstanceData.ob2 : ConstanceData.dob2,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget onBoardin3(bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: MediaQuery.of(context).padding.top + (isTablet ? 40 : 60),
          bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Make fast and easy \npayments through the app now.",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: isTablet ? 24 : 18,
                  )),
          SizedBox(
            height: isTablet ? 30 : 40,
          ),
          Expanded(
            child: Center(
              child: Image.asset(
                AppTheme.isLightTheme ? ConstanceData.ob3 : ConstanceData.dob3,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
