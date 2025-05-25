import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/caregiver_info/personal_info.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final AnimationController animationController;

  const HomeScreen({super.key, required this.animationController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  bool isLoading = true;
  String userProfileStatus = '';
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkUserProfile();
  }

  Future<void> _checkUserProfile() async {
    String userId = _authService.getCurrentUser()!.uid;
    var userDoc =
        await FirebaseFirestore.instance.collection("Users").doc(userId).get();

    if (userDoc.exists) {
      String userType = userDoc.data()!['userType'] ?? '';
      if (userType == 'giver') {
        var caregiverDoc = await FirebaseFirestore.instance
            .collection('caregiver-info')
            .doc(userId)
            .get();

        setState(() {
          userProfileStatus = caregiverDoc.exists
              ? 'Review in Progress'
              : 'Update Caregiver Profile';
        });
      } else {
        setState(() {
          userProfileStatus = 'Profile Not Available';
        });
      }
    } else {
      setState(() {
        userProfileStatus = 'Profile Not Available';
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    userProfileStatus,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (userProfileStatus == 'Update Caregiver Profile')
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            //HomeNextInterviewNotification(),
                            const UserDetailsPage(),
                          ),
                        );
                      },
                      child: Container(
                        height: 40,
                        width: 180,
                        decoration: BoxDecoration(
                          color: HexColor("#FE9870"),
                          borderRadius:
                          BorderRadius.all(
                              Radius.circular(15)),
                        ),
                        child: Center(
                          child: Text(
                              "Update Care Giver Profile",
                              textAlign:
                              TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                  fontSize: 12,
                                  color:
                                  Colors.white,
                                  fontWeight:
                                  FontWeight
                                      .bold)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
