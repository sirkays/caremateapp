import 'package:caremate/Splash/onboarding.dart';
import 'package:caremate/auth/email_verification.dart';
import 'package:caremate/Widget/pageview.dart';
import 'package:caremate/Widget/pagescreen_giver.dart';    // <-- make sure this path is correct
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:flutter/material.dart';
import 'auth_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<User?> _getCurrentUser() async {
    return FirebaseAuth.instance.currentUser;
  }

  Future<String?> _getUserType(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();
    if (doc.exists) {
      return (doc.data()!['userType'] as String).toLowerCase();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    return FutureBuilder<User?>(
      future: _getCurrentUser(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          );
        }

        if (snap.hasError) {
          return const Center(child: Text('Something went wrong'));
        }

        // not signed in
        if (!snap.hasData || snap.data == null) {
          return const OnBoardingScreen();
        }

        final user = snap.data!;

        // signed in but email not verified
        if (!user.emailVerified) {
          return const EmailVerification();
        }

        // signed in & verified → mark online
        auth.setUserOnlineStatusRealtimeDB();
        // now fetch the userType from Firestore
        return FutureBuilder<String?>(
          future: _getUserType(user.uid),
          builder: (context, typeSnap) {
            if (typeSnap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              );
            }

            if (typeSnap.hasError) {
              return const Center(child: Text('Failed to load user type'));
            }

            final userType = typeSnap.data;


            // you can still notify your AuthService if you want:
            //auth.setUserType(userType);

            // choose screen based on userType
            switch (userType) {
              case 'hire':
                return const PageScreen();
              case 'giver':
                return const PageScreenGiver();
              default:
              // fallback if you ever add more types or if it's missing
                return const PageScreen();
            }
          },
        );
      },
    );
  }
}
