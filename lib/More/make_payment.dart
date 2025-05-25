// ignore_for_file: prefer_const_constructors, prefer_typing_uninitialized_variables, avoid_unnecessary_containers, file_names

import 'dart:convert';

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/More/90_more_payment_method_add_new_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class MakePaymentScreen extends StatefulWidget {
  const MakePaymentScreen({super.key});

  @override
  State<MakePaymentScreen> createState() =>
      _MakePaymentScreenState();
}

class _MakePaymentScreenState extends State<MakePaymentScreen> {
  var doNothing;
  Map<String, dynamic>? intentPaymentData;
  @override
  void initState() {
    super.initState();
    Stripe.publishableKey = "pk_live_51R8LS8P7qhVcR6RnsAV9oMc3MzJCYqt5paH5WKt1V6xDUGhCQG7EnIFuEwRCvULLKmTeZTIp5Pj3CfeabTgBbgOh00AIMCo3Mn"; // Replace with your actual key
    Stripe.instance.applySettings();
  }

  Future<void> showPaymentSheet() async {
    try {
      // Present the sheet and await the result directly
      await Stripe.instance.presentPaymentSheet();

      // If we reach here, the payment succeeded
      setState(() {
        intentPaymentData = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment successful")),
      );
    } on StripeException catch (e) {
      // User cancelled the sheet
      if (e.error.code == FailureCode.Canceled) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(content: Text("Payment canceled by user")),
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

  makeIntentForPayment(amountToBeCharge, currency) async{
    try{
      Map<String , dynamic>? paymentInfo =
          {
            "amount": amountToBeCharge.toString(),
            "currency":currency,
            "payment_method_types[]":"card",
          };

      var responseFromStripeAPI = await http.post(
        Uri.parse("https://api.stripe.com/v1/payment_intents"),
        body:paymentInfo,
        headers:
          {
            "Authorization":"Bearer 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",
            "Content-Type":"application/x-www-form-urlencoded"
          }
      );

      print("response from API = ${responseFromStripeAPI.body}");

      return jsonDecode(responseFromStripeAPI.body);
    }catch(errorMsg, s){
      print(errorMsg.toString());
    }
  }
  paymentSheetInitialization(amountToBeCharge, currency) async{
    try{
      intentPaymentData = await makeIntentForPayment(amountToBeCharge, currency);

      await Stripe.instance.initPaymentSheet(paymentSheetParameters: SetupPaymentSheetParameters(
        allowsDelayedPaymentMethods: true,
        paymentIntentClientSecret: intentPaymentData!["client_secret"],
        style: ThemeMode.light,
        merchantDisplayName: "CareMate"
      )).then((val){
        print(val);
      });

      showPaymentSheet();
    }catch (errorMsg, s){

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
          merchantDisplayName: 'Your Company',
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
                          builder: (context) => const PaymentAd()),
                    );
                  },
                  child: Image.asset(
                    ConstanceData.h41,
                    height: 30,
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 30,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  com(ConstanceData.caremate, "Premium Subscription - £30",
                      "30 pounds per month"),
                  SizedBox(
                    height: 20,
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget com(String img2, String tex1, String tex2) {
    return Container(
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
                  tex2,
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 10,
                      color: Theme.of(context).hintColor,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 5,
                ),
                InkWell(
                  onTap: (){
                    paymentSheetInitialization(200, "USD");
                  },
                  child: Container(
                    height: 40,
                    width: 130,
                    decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.all(
                            Radius.circular(15))),
                    child: Center(
                      child: Text("Make Payment",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          )),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );

  }
}
/*Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        // dismissible: DismissiblePane(onDismissed: () {}),
        children: [
          SlidableAction(
            // An action can be bigger than the others.
            onPressed: doNothing,
            backgroundColor: HexColor("#FE9870"),
            foregroundColor: Colors.white,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: doNothing,
            backgroundColor: HexColor("#FA4169"),
            foregroundColor: Colors.white,
            label: 'Save',
          ),
        ],
      ),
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
                    tex2,
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 10,
                        color: Theme.of(context).disabledColor,
                        fontWeight: FontWeight.bold),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );*/