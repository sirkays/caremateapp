import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class AuthService{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? getCurrentUser(){
    return _auth.currentUser;
  }
  void setUserOnlineStatusRealtimeDB() {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DatabaseReference userStatusRef = FirebaseDatabase.instance.ref("users/${user.uid}/status");
    DatabaseReference connectedRef = FirebaseDatabase.instance.ref(".info/connected");

    connectedRef.onValue.listen((event) {
      final connected = event.snapshot.value as bool? ?? false;
      if (connected) {
        userStatusRef.set("online");
        userStatusRef.onDisconnect().set("offline"); // Mark offline on disconnect
      }
    });
  }

  Future <String> getUserType() async{
    var box = await Hive.openBox('userBox');
    return box.get('userType');
  }
  Future<void> setUserType() async {
    String userId = getCurrentUser()!.uid;

    var userDoc = await FirebaseFirestore.instance
        .collection("Users")
        .doc(userId)
        .get();

    if (userDoc.exists) {
      String? userType = userDoc.data()?['userType'];
      if (userType != null) {
        var box = await Hive.openBox('userBox');
        box.put('userType', userType);

      }
    }
  }


  Future<bool> checkUserJustRegisterComplete(String uid) async {
    // Replace `users` with your actual Firestore collection name
    final doc = await _firestore.collection('Users').doc(uid).get();
    return doc.exists & doc.get("isDone"); //
  }

  Future<String?> loadProfileImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return "";
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();
    return (doc.data()?['profileImageUrl'] as String?) ?? null;
  }

  Future<void> markUserRegistrationComplete(String uid) async {
    final docRef = _firestore.collection('Users').doc(uid);
    await docRef.update({'isDone': true});
  }
  // sign in
  Future<UserCredential> signInWithEmailPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email, password: password,
      );
      final docRef = _firestore.collection('Users').doc(userCredential.user!.uid);
      final doc = await docRef.get();
      if (!doc.exists){
        await docRef.set(
            {
              'uid':userCredential.user!.uid,
              'email':email,
              'userType':"giver",
              'darkMode':false,
              'createdAt': FieldValue.serverTimestamp(),
            }
        );
      }
      setUserOnlineStatusRealtimeDB();

      return userCredential; // Return the userCredential object here
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }
  Future<void> updateEmail2(String newEmail,String? oldEmail, uid) async{
    final docRef = _firestore.collection('Users').doc(uid);
    if(newEmail != oldEmail){
      await docRef.update({'email': newEmail});
    }

  }

  Future<void> updateEmail(String newEmail, String currentEmail, String userId, String password) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null && user.email == currentEmail) {
        // Reauthenticate the user
        AuthCredential credential = EmailAuthProvider.credential(
          email: currentEmail,
          password: password,
        );
        await user.reauthenticateWithCredential(credential);
        await user.verifyBeforeUpdateEmail(newEmail);
      } else {
        throw Exception("Current email does not match the logged-in user.");
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') {
        throw Exception("Network error occurred. Please check your connection and try again.");
      } else {
        throw Exception("Error updating email: ${e.message}");
      }
    } catch (e) {
      print("Error updating email: $e");
      throw Exception("Failed to update email. Please try again.");
    }
  }

  Future<bool> checkIfEmailExists(String email) async {
    try {

      final querySnapshot = await FirebaseFirestore.instance
          .collection('Users') // Ensure this matches your collection name
          .where('email', isEqualTo: email.trim().toLowerCase()) // Match field name
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print("Error checking email existence: $e");
      throw Exception("Failed to check email existence.");
    }
  }
  Future<UserCredential> signUpWithEmailPassword(
      String email, password, fullName, userType,
      ) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      Duration subscriptionLength = const Duration(days: 7);
      final expireTimestamp = Timestamp.fromDate(DateTime.now().add(subscriptionLength));

      await _firestore.collection("Users").doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'email': email,
        'userType': userType,
        'fullName': fullName,
        'darkMode': false,
        'createdAt': FieldValue.serverTimestamp(),
        'userSubscription': 'standard',
        'userSubscriptionExpireDate': expireTimestamp,
      });

      // Call Django API to send emails
     // await _sendWelcomeEmails(email, fullName, userType);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  Future<void> _sendWelcomeEmails(String email, String fullName, String userType) async {
    final url = Uri.parse('https://dev.counterfix.io/api/send-welcome-emails/');
    final headers = {'Content-Type': 'application/json'};
    final body = json.encode({
      'email': email,
      'fullName': fullName,
      'userType': userType,
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode != 200) {
      throw Exception('Failed to send welcome emails: ${response.body}');
    }
  }
  // sign out
 Future<void> signOut() async{
    return await _auth.signOut();
 }

}