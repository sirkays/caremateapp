// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/create_request.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/More/make_payment.dart';
import 'package:caremate/messages/chat_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CaregiverProfileScollScreen extends StatefulWidget {
  final String receiverUid;
  // Add this to accept recipient's UID

  const CaregiverProfileScollScreen({super.key, required this.receiverUid});

  @override
  State<CaregiverProfileScollScreen> createState() =>
      _CaregiverProfileScollScreenState();
}

class _CaregiverProfileScollScreenState
    extends State<CaregiverProfileScollScreen> {
  int pageNumber = 0;
  User? currentUser = FirebaseAuth.instance.currentUser;
  bool _isCaregiver = false;
  String _username = "";
  String _email = "";
  String? requestId;
  bool isSubscriptionExpired = false;

  final PageController _pageController = PageController();

  Future<void> _checkExistingRequest() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    QuerySnapshot requestSnapshot = await FirebaseFirestore.instance
        .collection('requests')
        .where('senderUid', isEqualTo: currentUserId)
        .where('receiverUid',
            isEqualTo: widget.receiverUid) // Ensuring only active requests
        .limit(1)
        .get();

    if (requestSnapshot.docs.isNotEmpty) {
      setState(() {
        requestId = requestSnapshot.docs.first.id;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _checkCaregiverStatus();
    _checkExistingRequest();
  }

  Future<void> _checkCaregiverStatus() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    if (currentUserId != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(currentUserId)
          .get();

      setState(() {
        _isCaregiver = doc.exists;
        if (_isCaregiver) {
          var snapshot = doc.data() as Map<String, dynamic>;
          _username =
              snapshot['fullName'] ?? ''; // Default to empty string if null
          _email = snapshot['email'] ?? ''; // Default to empty string if null
        }
      });
    }
  }

  Future<bool> checkIfSubscriptionExpired() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;

    final userDoc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists ||
        !userDoc.data()!.containsKey('userSubscriptionExpireDate')) {
      return true; // Treat as expired if no date
    }

    final expiryTimestamp = userDoc['userSubscriptionExpireDate'];

    if (expiryTimestamp == null) return true;

    DateTime expiryDate = expiryTimestamp.toDate();
    return expiryDate.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Add the image at the top of the screen
          InkWell(
            onTap: () {
              // your existing tap logic
            },
            child: FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('Users')
                  .doc(widget.receiverUid) // make sure you have userId in scope
                  .get(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: 80,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                if (!snap.hasData || !snap.data!.exists) {
                  // fallback to the asset if no document
                  return Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.e03
                        : ConstanceData.e03,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  );
                }

                final data = snap.data!.data() as Map<String, dynamic>;
                final url = data['profileImageUrl'] as String?;
                if (url != null && url.isNotEmpty) {
                  return Image.network(
                    url,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  );
                } else {
                  // still no URL? show the asset
                  return Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.e03
                        : ConstanceData.e03,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  );
                }
              },
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top +
                20, // Adjust top padding for status bar
            left: 16, // Adjust left padding
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Image.asset(
                AppTheme.isLightTheme ? ConstanceData.h31 : ConstanceData.dh31,
                height: 25,
              ),
            ),
          ),
          // Existing content
          Padding(
            padding: EdgeInsets.only(
                left: 0,
                right: 0,
                top: MediaQuery.of(context).padding.top +
                    20 +
                    MediaQuery.of(context).size.height *
                        0.3, // Adjust the top padding to account for the image
                bottom: MediaQuery.of(context).padding.bottom + 16),
            child: Column(
              children: [
                SizedBox(
                  height: 20,
                ),
                Container(
                  color: Colors.white,
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 20, right: 20, top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              _pageController.jumpToPage(0);
                              pageNumber = 0;
                            });
                          },
                          child: Column(
                            children: [
                              Text("SUMMARY",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          fontSize: 12,
                                          color: pageNumber == 0
                                              ? Theme.of(context).primaryColor
                                              : Theme.of(context)
                                                  .disabledColor)),
                              SizedBox(
                                height: 5,
                              ),
                              Container(
                                  height: 2,
                                  width: 40,
                                  color: pageNumber == 0
                                      ? Theme.of(context).primaryColor
                                      : AppTheme.isLightTheme
                                          ? Colors.white
                                          : Colors.black),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 20,
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _pageController.jumpToPage(2);
                              pageNumber = 2;
                            });
                          },
                          child: Column(
                            children: [
                              Text("REVIEWS",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                        fontSize: 12,
                                        color: pageNumber == 2
                                            ? Theme.of(context).primaryColor
                                            : Theme.of(context).disabledColor,
                                      )),
                              SizedBox(
                                height: 5,
                              ),
                              Container(
                                  height: 2,
                                  width: 40,
                                  color: pageNumber == 2
                                      ? Theme.of(context).primaryColor
                                      : AppTheme.isLightTheme
                                          ? Colors.white
                                          : Colors.black),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (value) {
                      setState(() {
                        pageNumber = value;
                      });
                    },
                    children: [
                      onBoardin1(),
                      onBoardin3(),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
          // Bottom container
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 100,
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
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('user_feedback')
                                .where('caregiver_uid',
                                    isEqualTo: widget.receiverUid)
                                .orderBy('created_at', descending: true)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Center(
                                    /*child: CircularProgressIndicator()*/);
                              }
                              if (!snapshot.hasData ||
                                  snapshot.data!.docs.isEmpty) {
                                return Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center, // This centers the children horizontally
                                      crossAxisAlignment: CrossAxisAlignment.center, // O
                                      children: [
                                        Image.asset(ConstanceData.h16,
                                            height: 15),
                                        Text("0.0",
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                )),
                                        Text(" ( 0 reviews)",
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(
                                                  fontSize: 12,
                                                  color: Theme.of(context)
                                                      .disabledColor,
                                                )),
                                      ],
                                    ),
                                  ],
                                );
                              }

                              var remarks = snapshot.data!.docs;
                              int totalRemarks = remarks.length;
                              double totalRating = 0.0;

                              for (var doc in remarks) {
                                var remarkData =
                                    doc.data() as Map<String, dynamic>;
                                if (remarkData.containsKey('rating')) {
                                  totalRating +=
                                      (remarkData['rating'] as num).toDouble();
                                }
                              }
                              double averageRating = totalRemarks > 0
                                  ? totalRating / totalRemarks
                                  : 0.0;

                              return Column(

                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center, // This centers the children horizontally
                                    crossAxisAlignment: CrossAxisAlignment.center, // O
                                    children: [
                                      Image.asset(ConstanceData.h16,
                                          height: 15),
                                      Text(averageRating.toStringAsFixed(1),
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge!
                                              .copyWith(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              )),
                                      Text(" ( $totalRemarks reviews)",
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge!
                                              .copyWith(
                                                fontSize: 12,
                                                color: Theme.of(context)
                                                    .disabledColor,
                                              )),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 6,
                      ),
                      _isCaregiver
                          ? SizedBox.shrink()
                          : FutureBuilder<bool>(
                              future: checkIfSubscriptionExpired(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center();/*CircularProgressIndicator(
                                    valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.blue),
                                  );*/
                                }

                                bool isSubscriptionExpired =
                                    snapshot.data ?? true;

                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.center, // This centers the children horizontally
                                  crossAxisAlignment: CrossAxisAlignment.center, // O
                                  children: [
                                    if (isSubscriptionExpired)
                                      InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => MakePaymentScreen(),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          height: 40,
                                          width: 130,
                                          decoration: BoxDecoration(
                                            color:
                                            Theme.of(context).primaryColor,
                                            borderRadius:
                                            const BorderRadius.all(
                                                Radius.circular(15)),
                                          ),
                                          child: Center(
                                            child: Text("Subscribe",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayLarge!
                                                  .copyWith(
                                                fontSize: 12,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )

                                    else ...[
                                      InkWell(
                                        onTap: () {
                                          if (requestId != null) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    RequestManagerScreen(
                                                        requestId: requestId!),
                                              ),
                                            );
                                          } else {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    RequestinterviewStep1PlanScreen(
                                                        receiverUid:
                                                            widget.receiverUid),
                                              ),
                                            );
                                          }
                                        },
                                        child: Container(
                                          height: 40,
                                          width: 130,
                                          decoration: BoxDecoration(
                                            color:
                                                Theme.of(context).primaryColor,
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(15)),
                                          ),
                                          child: Center(
                                            child: Text(
                                              requestId != null
                                                  ? "Manage Request"
                                                  : "Send Request",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayLarge!
                                                  .copyWith(
                                                    fontSize: 12,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  MessagesChatScreenAlt(
                                                fullName: _username,
                                                receiverEmail: _email,
                                                receiverID: widget.receiverUid,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          height: 40,
                                          width: 130,
                                          decoration: BoxDecoration(
                                            color:
                                                Theme.of(context).primaryColor,
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(15)),
                                          ),
                                          child: Center(
                                            child: Text(
                                              "Chat",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayLarge!
                                                  .copyWith(
                                                    fontSize: 12,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ]
                                  ],
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget onBoardin1() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(widget.receiverUid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Center(child: Text("No data found"));
        }

        var data = snapshot.data!.data() as Map<String, dynamic>;
        return Container(
          color: Colors.white,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(
                    left: 10,
                    right: 10,
                    top: 16,
                    bottom: MediaQuery.of(context).padding.bottom + 16,
                  ),
                  children: [
                    Text("About me",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text(
                        data["userInfo"]["aboutYou"] ??
                            "No description available",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 12)),
                    SizedBox(height: 10),

                    /*Divider(),
                  SizedBox(height: 30),
                  Text("Ratings",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),

                  Row(
                    children: [
                      Text("\$${data['min_rate'] ?? 0} - \$${data['max_rate'] ?? 0} per hour",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(fontSize: 14)),
                    ],
                  ),*/

                    /*Divider(),
                  SizedBox(height: 30),
                  Text("General Availability",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  Text(data["availability"] ?? "No availability info",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12)),

                  SizedBox(height: 10),*/
                    Divider(),
                    SizedBox(height: 30),
                    Text("Special Experience",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 20),
                    ...List.generate(
                      (data['userProfessional']['skill'] as List?)?.length ?? 0,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          data['userProfessional']['skill']?[index]['name'] ??
                              "N/A", // Access 'name' inside each skill map
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(fontSize: 12),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    SizedBox(
                      height: 20,
                    ),
                    if ((data['checks']?['background'] ?? '0') == '1' ||
                        (data['checks']?['vehicle'] ?? '0') == '1' ||
                        (data['checks']?['first_aid'] ?? '0') == '1' ||
                        (data['checks']?['cpr'] ?? '0') == '1') ...[
                      Divider(),
                      Text("Trust and Safety",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                    if ((data['checks']?['background'] ?? '0') == '1') ...[
                      sem(ConstanceData.a25, "Background Check"),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                    if ((data['checks']?['vehicle'] ?? '0') == '1') ...[
                      sem(ConstanceData.a36, "Vehicle records check"),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                    if ((data['checks']?['first_aid'] ?? '0') == '1') ...[
                      sem(ConstanceData.a37, "First aid certification"),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                    if ((data['checks']?['cpr'] ?? '0') == '1') ...[
                      sem(ConstanceData.a38, "CPR certification"),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                    Text("Education",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text(
                        "Course: ${data["userEducation"]["course"]}" ??
                            "No education info",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 12)),
                    SizedBox(height: 5),
                    Text(
                        "University: ${data["userEducation"]["university"]}" ??
                            "No education info",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 12)),
                    SizedBox(height: 5),
                    Text(
                        "Year: ${data["userEducation"]["year"]}" ??
                            "No education info",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 12)),
                    SizedBox(height: 10),
                    Divider(),
                    SizedBox(height: 30),
                    Text("Languages",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text(
                        data["otherInfoData"]["languagesSpoken"] ??
                            "No languages listed",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 12)),
                    SizedBox(height: 10),
                    SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget onBoardin3() {
    return Container(
      color: Colors.white,
      child: ListView(
        padding: EdgeInsets.only(
            left: 10, bottom: MediaQuery.of(context).padding.bottom + 16),
        children: [
          Column(
            children: [
              SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Reviews",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(
                        height: 5,
                      ),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('user_feedback')
                            .where('caregiver_uid',
                                isEqualTo: widget.receiverUid)
                            .orderBy('created_at', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          }
                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return Column(
                              children: [
                                // Show default values if no reviews exist
                                Row(
                                  children: [
                                    Image.asset(ConstanceData.h16, height: 15),
                                    Text("0.0",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            )),
                                    Text(" ( 0 reviews)",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(
                                              fontSize: 12,
                                              color: Theme.of(context)
                                                  .disabledColor,
                                            )),
                                  ],
                                ),
                              ],
                            );
                          }

                          var remarks = snapshot.data!.docs;

                          // Compute total count
                          int totalRemarks = remarks.length;

                          // Compute overall rating
                          double totalRating = 0.0;
                          for (var doc in remarks) {
                            var remarkData = doc.data() as Map<String, dynamic>;
                            if (remarkData.containsKey('rating')) {
                              totalRating +=
                                  (remarkData['rating'] as num).toDouble();
                            }
                          }
                          double averageRating = totalRemarks > 0
                              ? totalRating / totalRemarks
                              : 0.0;

                          return Column(
                            children: [
                              // Display overall rating & total remarks
                              Row(
                                children: [
                                  Image.asset(ConstanceData.h16, height: 15),
                                  Text(averageRating.toStringAsFixed(1),
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          )),
                                  Text(" ( $totalRemarks reviews)",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 12,
                                            color:
                                                Theme.of(context).disabledColor,
                                          )),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: 30,
              ),
              FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('caregiver-info')
                      .doc(widget
                          .receiverUid) // Assuming `receiverUid` is the caregiver's ID
                      .get(),
                  builder: (context, caregiverSnapshot) {
                    if (caregiverSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (!caregiverSnapshot.hasData ||
                        !caregiverSnapshot.data!.exists) {
                      return Center(child: Text("Caregiver not found"));
                    }

                    // Extract full name
                    var caregiverData =
                        caregiverSnapshot.data!.data() as Map<String, dynamic>;

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('user_feedback')
                          .where('caregiver_uid', isEqualTo: widget.receiverUid)
                          .orderBy('created_at', descending: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return Center(child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(child: Text("No reviews available."));
                        }

                        var remarks = snapshot.data!.docs;

                        return ListView.builder(
                          padding: EdgeInsets.all(16),
                          itemCount: remarks.length,
                          shrinkWrap: true, // Prevents unbounded height issue
                          physics:
                              NeverScrollableScrollPhysics(), // Disables inner scrolling
                          itemBuilder: (context, index) {
                            var remarkData =
                                remarks[index].data() as Map<String, dynamic>;
                            return com3(
                              ConstanceData
                                  .a48, // You can update this dynamically if needed
                              remarkData['fullName'],
                              remarkData['rating'].toString(),
                              (remarkData['created_at'] as Timestamp)
                                  .toDate()
                                  .toString()
                                  .split(' ')[0],
                              remarkData['remark'] ??
                                  "No remark", // Format date
                            );
                          },
                        );
                      },
                    );
                  }),
              SizedBox(
                height: 80,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget com(String tex) {
    return Row(
      children: [
        CircleAvatar(
          radius: 3,
          backgroundColor: AppTheme.isLightTheme ? Colors.black : Colors.white,
        ),
        SizedBox(
          width: 10,
        ),
        Expanded(
          child: Text(tex,
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14,
                  )),
        )
      ],
    );
  }

  Widget sem(String img, String tex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Image.asset(
          img,
          height: 40,
        ),
        SizedBox(
          width: 10,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tex,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 5,
            ),
            Text("Completed",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 10, color: Theme.of(context).disabledColor))
          ],
        )
      ],
    );
  }

  Widget com2(String tex1, String tex2) {
    return Container(
      decoration: BoxDecoration(
        color:
            AppTheme.isLightTheme ? HexColor("#D6FFE7") : HexColor("#3A3A3C"),
        borderRadius: BorderRadius.all(
          Radius.circular(15),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tex1,
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: HexColor("#0EAD69"))),
                SizedBox(
                  height: 5,
                ),
                Text(tex2,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 12, color: HexColor("#0EAD69"))),
              ],
            ),
            Spacer(),
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? Colors.white
                    : Theme.of(context).primaryColor,
                borderRadius: BorderRadius.all(
                  Radius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a42
                        : ConstanceData.da42,
                    height: 30,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget com3(
      String img, String tex1, String tex2, String tex3, String remark) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Row(
              children: [
                Image.asset(
                  img,
                  height: 50,
                ),
                SizedBox(
                  width: 20,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tex1,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                    SizedBox(
                      height: 5,
                    ),
                    Row(
                      children: [
                        Image.asset(
                          ConstanceData.h16,
                          height: 15,
                        ),
                        Text(tex2,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                )
              ],
            ),
            Text(tex3,
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12, color: Theme.of(context).disabledColor)),
          ],
        ),
        SizedBox(
          height: 15,
        ),
        Text(remark,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 14,
                )),
        SizedBox(
          height: 20,
        ),
        /*Row(
          children: [
            Text("Reply",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14, color: Theme.of(context).primaryColor)),
            SizedBox(
              width: 50,
            ),
            Text("Report",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14, color: Theme.of(context).disabledColor)),
            Spacer(),
            Image.asset(
              ConstanceData.h13,
              height: 20,
            )
          ],
        ),*/
      ],
    );
  }
}
