// ignore_for_file: prefer_const_constructors, prefer_typing_uninitialized_variables, avoid_unnecessary_containers, file_names

import 'dart:convert';

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/More/payment_history.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // For date formatting

class MakePaymentScreen extends StatefulWidget {
  const MakePaymentScreen({super.key});

  @override
  State<MakePaymentScreen> createState() => _MakePaymentScreenState();
}

class _MakePaymentScreenState extends State<MakePaymentScreen> {
  var doNothing;
  bool _loading = false;
  bool _loading2 = false;
  Map<String, dynamic>? intentPaymentData;
  List<Map<String, dynamic>> subscriptions = [];

  @override
  void initState() {
    super.initState();
    Stripe.publishableKey =
        "pk_test_51R8LS8P7qhVcR6RnOwFqdXLTdClB6Vw7hJKor7Ikdoa2qKSJSCQQnoA4oSvKz9SKP9O4uZxK4mI1Ri4dQno3lP1N00fxIqybb7"; // Replace with your actual key
    Stripe.instance.applySettings();
    fetchSubscriptions();
  }

  Future<void> _handlePayment(String name, int amount) async {
    setState(() => _loading = true);
    try {
      await paymentSheetInitialization(amount, 'GBP');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment error: \$e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<Map<String, dynamic>> getUserSubscriptionStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('No user signed in');

    final userDoc = await FirebaseFirestore.instance.collection('Users').doc(user.uid).get();
    final data = userDoc.data();
    if (data == null) return {'subscribed': false};

    final rawSub = data['userSubscription'];
    final isSubscribed = (rawSub is bool)
        ? rawSub
        : (rawSub is String); // handle string "true"

    return {
      'subscribed': isSubscribed,
      'userSubscription':data['userSubscription'],
      'expireDate': data['userSubscriptionExpireDate'],
    };
  }

  Future<void> fetchSubscriptions() async {
    setState(() => _loading = true);
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('subscription').get();
      final items = snapshot.docs
          .map((doc) => {
                'name': doc['name'] ?? 'No Name',
                'amount': doc['amount'] ?? 0,
              })
          .toList();

      setState(() {
        subscriptions = items;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }
  Future<void> createNotification({
    required String userId,
    required String note,
    required String page,
    Map<String, dynamic>? others,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'user_id': userId,
        'note': note,
        'page': page,
        'others': others ?? {},
        'created_at': Timestamp.now(),
        'seen':false,
      });
      print("Notification created successfully");
    } catch (e) {
      print("Failed to create notification: $e");
    }
  }
  Future<void> showPaymentSheet(amountToBeCharge) async {
    try {
      await Stripe.instance.presentPaymentSheet();
      //print("Payment Intent Response: $intentPaymentData");

      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
      final userData = await _fetchUserData();

      final userSubscription = userData['userSubscription'];
      final userSubscriptionExpireDate = userData['userSubscriptionExpireDate'];
      // Define the subscription length and expiration date
      Duration subscriptionLength = const Duration(days: 30);
      final expireDate = DateTime.now().add(subscriptionLength);
      final expireTimestamp = Timestamp.fromDate(expireDate);
      // Update the current user's document in the "Users" collection
      await firestore.collection("Users").doc(currentUserId).update({
        'userSubscription': userSubscription,
        'userSubscriptionExpireDate': expireTimestamp,
      });

      await recordPayment(
        planName: userSubscription,
        userId: currentUserId,
        amountPaid: double.parse("$amountToBeCharge"), // Replace with actual payment value
        subscriptionExpireDate: expireDate,
      );
      String note = "You just subscribe to $userSubscription with expiring date: $expireDate";
      await createNotification(userId: currentUserId, note: note, page: "history");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Payment successful"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          duration: Duration(seconds: 3),
        ),
      );
    } on StripeException catch (e) {
      // User cancelled the sheet
      if (e.error.code == FailureCode.Canceled) {
        showDialog(
          context: context,
          builder: (_) =>
              AlertDialog(content: Text("Payment canceled by user")),
        );
      } else {
        // Some other Stripe-related error
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text("Payment error"),
            content: Text(e.error.localizedMessage ?? "Unknown error"),
          ),
        );
      }
    } catch (e, s) {
      // Any non-Stripe exceptions
      print("Unexpected error: $e\n$s");
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Error"),
          content: Text("An unexpected error occurred."),
        ),
      );
    } finally {
      // Always clear/reset state so the sheet can be re-used
      setState(() {
        intentPaymentData = null;
      });
    }
  }



  Future<Map<String, dynamic>> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('No user logged in');
    }

    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get(); // get the document for this UID

    if (!doc.exists) {
      throw Exception('User document does not exist');
    }
    final data = doc.data()!;
    return {
      'userId': user.uid,
      'userName': data['fullName'], // assumes you stored 'name' field
      'userEmail': data['email'],
      "userSubscription": data['userSubscription'],
      "userSubscriptionExpireDate":
          data['userSubscriptionExpireDate'] // assumes you stored 'email' field
    };
  }
  Future<void> recordPayment({
    required String planName,
    required String userId,
    required double amountPaid,
    required DateTime subscriptionExpireDate,
  }) async {
    final firestore = FirebaseFirestore.instance;

    final paymentData = {
      'planName':planName,
      'userId': userId,
      'amount': amountPaid,
      'paymentDate': Timestamp.now(),
      'subscriptionExpireDate': Timestamp.fromDate(subscriptionExpireDate),
    };

    await firestore.collection('PaymentHistory').add(paymentData);
  }

  makeIntentForPayment(amountToBeCharge, currency) async {
    try {
      final userData = await _fetchUserData();
      final userId = userData['userId'];
      final userName = userData['userName'];
      final userEmail = userData['userEmail'];

      Map<String, dynamic>? paymentInfo = {
        "amount": amountToBeCharge.toString(),
        "currency": currency,
        "payment_method_types[]": "card",
        "metadata[userId]": userId,
        "metadata[name]": userName,
        "metadata[email]": userEmail,
        "receipt_email": userEmail,
      };

      var responseFromStripeAPI = await http.post(
          Uri.parse("https://api.stripe.com/v1/payment_intents"),
          body: paymentInfo,
          headers: {
            "Authorization":
                "Bearer sk_test_51R8LS8P7qhVcR6Rn1FUnuDR2oLP8vlDLhlwDMlDEY3xgxZtxIT5sVd8nTzFXexHscUjpSiQPthjrVMbQhwwrVhTL00VGwmMu0f",
            "Content-Type": "application/x-www-form-urlencoded"
          });


      return jsonDecode(responseFromStripeAPI.body);
    } catch (errorMsg, s) {
      print(errorMsg.toString());
    }
  }

  paymentSheetInitialization(amountToBeCharge, currency) async {
    try {
      intentPaymentData =
          await makeIntentForPayment(amountToBeCharge, currency);

      await Stripe.instance
          .initPaymentSheet(
              paymentSheetParameters: SetupPaymentSheetParameters(
                  allowsDelayedPaymentMethods: true,
                  paymentIntentClientSecret:
                      intentPaymentData!["client_secret"],
                  style: ThemeMode.light,
                  merchantDisplayName: "CareMate"))
          .then((val) {
        print(val);
      });

      showPaymentSheet(amountToBeCharge);
    } catch (errorMsg, s) {
      print(errorMsg.toString());
    }
  }

  Future<void> startPayment() async {
    try {
      // Step 1: Create payment intent on the server
      final response = await http.post(
        Uri.parse('https://ccs1.xyz/create-payment-intent'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'amount': 1000, 'currency': 'usd'}),
      );

      final paymentIntentData = jsonDecode(response.body);

      // Step 2: Initialize payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntentData['clientSecret'],
          merchantDisplayName: 'Caremeate',
        ),
      );

      // Step 3: Present payment sheet
      await Stripe.instance.presentPaymentSheet();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment successful")),
      );
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 20,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.h31
                        : ConstanceData.dh31,
                    height: 25,
                  ),
                ),
                Text(
                  "Subscription",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PaymentHistoryScreen()),
                    );
                  },
                  child: Image.asset(
                    ConstanceData.history,
                    height: 30,
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 30,
            ),
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ))
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: subscriptions.length,
                      itemBuilder: (context, index) {
                        final sub = subscriptions[index];
                        return com(
                          ConstanceData.caremate,
                          sub['name'], // e.g., "Premium  - £30"
                          sub['amount'], // just amount like "30"
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget com(String img2, String tex1, int tex2) {
    return Padding(padding: const EdgeInsets.only(left: 0.0, top: 20.0, right: 0.0, bottom: 0.0),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppTheme.isLightTheme
                    ? Color.fromARGB(255, 231, 231, 231)
                    : Colors.transparent,
                blurRadius: 6.0,
                spreadRadius: 2.0,
                offset: Offset(0.0, 0.0),
              )
            ],
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.all(Radius.circular(15)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Image.asset(
                  img2,
                  height: 50,
                ),
                SizedBox(
                  width: 10,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tex1,
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                      "$tex2 pounds per month",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 10,
                          color: Theme.of(context).hintColor,
                          fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    FutureBuilder<Map<String, dynamic>>(
                        future: getUserSubscriptionStatus(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return SizedBox(
                              height: 40,
                              width: 130,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          if (snapshot.hasError) {
                            return Text("Error loading subscription info");
                          }

                          final data = snapshot.data!;
                          final bool isSubscribed = data['subscribed'];
                          final expireDateRaw = data['expireDate'];


                          DateTime? expireDate;

                          if (expireDateRaw is Timestamp) {
                            expireDate = expireDateRaw.toDate();
                          } else if (expireDateRaw is String) {
                            expireDate = DateTime.tryParse(expireDateRaw);
                          }

                          final bool isExpired = expireDate == null || expireDate.isBefore(DateTime.now());

                          String sub;
                          if(tex1.toLowerCase() == data['userSubscription']){
                            final formattedDate = DateFormat.yMMMd().format(expireDate!);
                             sub = 'Expiration Date: $formattedDate';
                             tex1 = "$tex1 Subscription - £$tex2";
                          }else{
                             return SizedBox(height: 10,);
                          }
                          if (isSubscribed && !isExpired) {

                            return Container(
                              height: 40,
                              width: 200,
                              decoration: BoxDecoration(
                                color: Colors.lightBlueAccent,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  sub,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }
                          return InkWell(
                            onTap: _loading2 ? null : () => _handlePayment(tex1, tex2),
                            child: Container(
                              height: 40,
                              width: 130,
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: _loading2
                                    ? SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.blue),
                                  ),
                                )
                                    : Text(
                                  'Make Payment',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),

                  ],
                )
              ],
            ),
          ),
        ),
    );
  }
}
