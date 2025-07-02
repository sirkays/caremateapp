// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/52_request_Interview_sent.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/pageview.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/auth/auth_gate.dart';
import 'package:caremate/messages/chat_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class RequestManagerScreen extends StatefulWidget {
  final String requestId;
  final String page;
  const RequestManagerScreen({super.key, required this.requestId, this.page = "0"});

  @override
  State<RequestManagerScreen> createState() => _RequestManagerScreenState();
}

class _RequestManagerScreenState extends State<RequestManagerScreen> {
  late Future<Map<String, dynamic>> _dataFuture;
  final TextEditingController _remarkController = TextEditingController();
  bool _isCaregiver = false;
  bool _isLoading = false;
  bool _isSubmitted = false;

  double _userRating = 0;
  String _submittedRemark = "";
  String fullName = "";
  final ScrollController _scrollController =
  ScrollController(); // Scroll controller
  late FocusNode _remarkFocusNode = FocusNode();
  final GlobalKey _submitButtonKey = GlobalKey(); // Focus node for text field


  Future<void> _checkCaregiverStatus() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    if (currentUserId != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(currentUserId)
          .get();

      setState(() {
        _isCaregiver = doc.exists;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _dataFuture = _fetchData();
    _checkCaregiverStatus();
    fetchFeedback();
    _remarkFocusNode.addListener(() {
      if (_remarkFocusNode.hasFocus) {
        // Delay to ensure keyboard animation completes before scrolling
        Future.delayed(Duration(milliseconds: 300), () {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        });
      }
    });

  }

  Future<Map<String, dynamic>> _fetchData() async {
    // Fetch the request document
    DocumentSnapshot requestDoc = await FirebaseFirestore.instance
        .collection('requests')
        .doc(widget.requestId)
        .get();

    if (!requestDoc.exists) {
      throw Exception("Request not found");
    }
    var requestData = requestDoc.data() as Map<String, dynamic>;

    // Fetch the user document using senderUid or receiverUid
    String userId =
    requestData['receiverUid']; // Change to 'receiverUid' if needed

    DocumentSnapshot caregiverInfo = await FirebaseFirestore.instance
        .collection(
        'caregiver-info') // Change this to the correct collection name
        .doc(userId)
        .get();

    DocumentSnapshot requestUser = await FirebaseFirestore.instance
        .collection('Users')
        .doc(userId)
          .get();

    return {
      'request': requestData,
      'caregiver_uid': userId,
      'request_uid': requestDoc.id,
      'request_user':requestUser.data() as Map<String, dynamic>,
      'caregiver_info': caregiverInfo.exists
          ? caregiverInfo.data() as Map<String, dynamic>
          : null,
    };
  }
  Future<void> fetchFeedback() async {
    DocumentSnapshot requestDoc = await FirebaseFirestore.instance
        .collection('requests')
        .doc(widget.requestId)
        .get();

    if (!requestDoc.exists) {
      throw Exception("Request not found");
    }

    String requestUid = requestDoc.id;

    String senderUid = "";

    try {
      // Query Firestore for documents where 'request_uid' matches
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('user_feedback')
          .where('request_uid', isEqualTo: requestUid)
          .get();

      var data = requestDoc.data() as Map<String, dynamic>?;

      if (data != null) {
        senderUid = data['senderUid'];
      }

      final userSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(senderUid)
          .get();

      if (!userSnap.exists) {
        throw Exception('User not found');
      }

      final userData = userSnap.data()!;

      fullName  = userData['fullName'];

      // Check if there are any documents
      if (querySnapshot.docs.isNotEmpty) {
        for (var doc in querySnapshot.docs) {
          setState(() {  // ✅ Update inside setState to trigger UI rebuild
            _submittedRemark = doc['remark'];
            _userRating = doc['rating'];
            _isSubmitted = true;
          });
        }
      } else {
        print("No feedback found for request_uid: $requestUid");
      }
    } catch (e) {
      print("Error fetching feedback: $e");
    }
  }
// Function to save to a collection (implement according to your database)
  Future<void> saveToCollection(
      double rating, String remark, String requestUid, String caregiverUid, String fullName) async {
    await FirebaseFirestore.instance.collection('user_feedback').add({
      'rating': rating,
      'remark': remark,
      'created_at': Timestamp.now(),
      'updated_at': Timestamp.now(),
      'request_uid': requestUid,
      'caregiver_uid':caregiverUid
    });
  }

  void _submitFeedback(String requestUid, caregiverUid) async {
    if (_userRating == 0) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please provide a rating.',
            style: TextStyle(color: Colors.white), // White text for contrast
          ),
          backgroundColor: Colors.red, // Red background
          behavior: SnackBarBehavior.floating, // Floating snackbar
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10), // Rounded corners
          ),
          duration: Duration(seconds: 3), // Duration before disappearing
        ),
      );

      return;
    }
    if (_remarkController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter a remark.',
            style: TextStyle(color: Colors.white), // White text for contrast
          ),
          backgroundColor: Colors.red, // Red background
          behavior: SnackBarBehavior.floating, // Floating snackbar
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10), // Rounded corners
          ),
          duration: Duration(seconds: 3), // Duration before disappearing
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await saveToCollection(_userRating, _remarkController.text, requestUid, caregiverUid, fullName);

      setState(() {
        _isSubmitted = true; // Mark feedback as submitted
        _submittedRemark = _remarkController.text; // Store submitted remark
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Feedback submitted successfully!')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit feedback. Try again!')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showConfirmationDialog(BuildContext context) {
    bool isLoading = false; // Track loading state

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          // Allows updating UI inside the dialog
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0), // Rounded edges
              ),
              title: Text(
                "Confirmation",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Text(
                  "Are you sure you want to proceed? This will cancel the request."),
              actions: [
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                    Navigator.of(context).pop(); // Close the modal
                  },
                  child: Text(
                    "Cancel",
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                    setState(() => isLoading = true); // Show loader

                    await FirebaseFirestore.instance
                        .collection('requests')
                        .doc(widget.requestId)
                        .update({'status': 'cancelled'});

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => RequestManagerScreen(
                              requestId: widget.requestId)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red, // Button color
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    )
                  )
                      : Text("Proceed"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        body: Column(children: [
          // Static Row at the top
          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: MediaQuery.of(context).padding.top + 20,
              bottom: MediaQuery.of(context).padding.bottom + 20,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    widget.page == '0'
                        ? Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              AuthGate()
                      ),
                    )
                        : Navigator.pop(context);
                  },
                  child: Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.h31
                        : ConstanceData.dh31,
                    height: 25,
                  ),
                ),
                Text(
                  "Manage",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 30),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                ),
                child: FutureBuilder<Map<String, dynamic>>(
                    future: _dataFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                        return Center(child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                        ));
                      }
                      if (snapshot.hasError || !snapshot.hasData) {
                        return Center(child: Text("Error loading data"));
                      }

                      var requestData = snapshot.data!['request'];
                      var data = snapshot.data!['caregiver_info'];
                      var caregiverUid = snapshot.data!['caregiver_uid'];



                      var requestUid = snapshot.data!['request_uid'];

                      var requestUser = snapshot.data!['request_user'];
                      return Padding(
                        padding: EdgeInsets.only(
                            left: 16,
                            right: 16,
                            top: MediaQuery.of(context).padding.top + 20,
                            bottom: MediaQuery.of(context).padding.bottom + 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  alignment: Alignment.topLeft,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(18),
                                      child: GestureDetector(
                                        onTap: () {},
                                        child: Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppTheme.isLightTheme
                                                    ? Color.fromARGB(
                                                    255, 231, 231, 231)
                                                    : Colors.transparent,
                                                blurRadius: 6.0,
                                                spreadRadius: 2.0,
                                                offset: Offset(0.0, 0.0),
                                              )
                                            ],
                                            color: Theme.of(context).cardColor,
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(15)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(15),
                                            child: Stack(
                                              alignment: Alignment.topRight,
                                              children: [
                                                Column(
                                                  children: [
                                                    Row(
                                                      crossAxisAlignment: data[
                                                      'verified'] ==
                                                          true
                                                          ? CrossAxisAlignment
                                                          .end
                                                          : CrossAxisAlignment
                                                          .center,
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      children: [
                                                        Column(
                                                          children: [
                                                            Visibility(
                                                              visible: data[
                                                              'verified'] ==
                                                                  true,
                                                              child: Column(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .e02,
                                                                    height: 30,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            data['verified'] ==
                                                                true
                                                                ? SizedBox(
                                                                height: 10)
                                                                : SizedBox(
                                                                height: 30),
                                                            Image.asset(
                                                              ConstanceData.h12,
                                                              height: 30,
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(width: 30),
                                                        Column(
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                          children: [
                                                            Text(
                                                              data['userInfo']['fullName'].length > 24
                                                                  ? "${data['userInfo']['fullName'].substring(0, 24)}..."
                                                                  : data['userInfo']['fullName'],
                                                              style: Theme.of(
                                                                  context)
                                                                  .textTheme
                                                                  .displayLarge!
                                                                  .copyWith(
                                                                fontSize:
                                                                12,
                                                                fontWeight:
                                                                FontWeight
                                                                    .bold,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 10),
                                                            Row(
                                                              children: [
                                                                Image.asset(
                                                                  ConstanceData
                                                                      .e01,
                                                                  height: 18,
                                                                ),
                                                                SizedBox(
                                                                    width: 5),
                                                                Row(
                                                                  children: [
                                                                    Text(
                                                                      "Preference",
                                                                      style: Theme.of(
                                                                          context)
                                                                          .textTheme
                                                                          .displayLarge!
                                                                          .copyWith(
                                                                        fontWeight:
                                                                        FontWeight.bold,
                                                                        fontSize:
                                                                        10,
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                        width:
                                                                        5),
                                                                    Text(
                                                                      "${data['availabilityData']['locationPreferences']}",
                                                                      style: Theme.of(
                                                                          context)
                                                                          .textTheme
                                                                          .displayLarge!
                                                                          .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 10),
                                                            Row(
                                                              children: [
                                                                Image.asset(
                                                                  ConstanceData
                                                                      .h15,
                                                                  height: 18,
                                                                ),
                                                                SizedBox(
                                                                    width: 5),
                                                                Text(
                                                                  data['userInfo']['address'].length > 20
                                                                      ? "${data['userInfo']['address'].substring(0, 20)}..."
                                                                      : data['userInfo']['address'],
                                                                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                    fontSize: 10,
                                                                    color: Theme.of(context).disabledColor,
                                                                  ),
                                                                )

                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 10),
                                                            Row(
                                                              children: [
                                                                Image.asset(
                                                                  ConstanceData
                                                                      .b5,
                                                                  height: 18,
                                                                ),
                                                                SizedBox(
                                                                    width: 5),
                                                                Text(
                                                                  "${data['availabilityData']['workingHours']['start_time']} - "
                                                                      "${data['availabilityData']['workingHours']['end_time']}",
                                                                  style: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .displayLarge!
                                                                      .copyWith(
                                                                    fontWeight:
                                                                    FontWeight.bold,
                                                                    fontSize:
                                                                    10,
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                    width: 5),
                                                                Text(
                                                                  data['userCare']['count'].length > 5
                                                                      ? "Care for ${data['userCare']['count'].substring(0, 4)}+"
                                                                      : "Care for ${data['userCare']['count']}",
                                                                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                    fontSize: 10,
                                                                    color: Theme.of(context).disabledColor,
                                                                  ),
                                                                ),

                                                              ],
                                                            ),
                                                            SizedBox(
                                                                height: 10),
                                                            StreamBuilder<QuerySnapshot>(
                                                              stream: FirebaseFirestore.instance
                                                                  .collection('user_feedback')
                                                                  .where('caregiver_uid', isEqualTo: caregiverUid)
                                                                  .orderBy('created_at', descending: true)
                                                                  .snapshots(),
                                                              builder: (context, snapshot) {
                                                                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                                                                  return Center(child: Text(
                                                                    "...",
                                                                  ));
                                                                }
                                                                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                                                                  return Column(
                                                                    children: [
                                                                      // Show default values if no reviews exist
                                                                      Row(
                                                                        children: [
                                                                          Image.asset(ConstanceData.h16, height: 15),
                                                                          Text("0.0",
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontSize: 12,
                                                                                fontWeight: FontWeight.bold,
                                                                              )),
                                                                          Text(" ( 0 reviews)",
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontSize: 12,
                                                                                color: Theme.of(context).disabledColor,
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
                                                                    totalRating += ( remarkData['rating'] as num).toDouble();
                                                                  }
                                                                }
                                                                double averageRating = totalRemarks > 0 ? totalRating / totalRemarks : 0.0;

                                                                return Column(
                                                                  children: [
                                                                    // Display overall rating & total remarks
                                                                    Row(
                                                                      children: [
                                                                        Image.asset(ConstanceData.h16, height: 15),
                                                                        Text(averageRating.toStringAsFixed(1),
                                                                            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                              fontSize: 12,
                                                                              fontWeight: FontWeight.bold,
                                                                            )),
                                                                        Text(" ( $totalRemarks reviews)",
                                                                            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                              fontSize: 12,
                                                                              color: Theme.of(context).disabledColor,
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
                                                  ],
                                                ),
                                                /*Image.asset(
                                          ConstanceData.h13,
                                          height: 20,
                                        ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 15, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: requestData['status'] ==
                                                'pending'
                                                ? Colors.orange
                                                .shade100 // Light orange for pending
                                                : requestData['status'] ==
                                                'active'
                                                ? Colors.lightBlue
                                                .shade100 // Light blue for active
                                                : Colors.red
                                                .shade100, // Red for cancelled
                                            borderRadius: BorderRadius.circular(
                                                30), // Pill shape
                                          ),
                                          child: Text(
                                            "${requestData['status'][0].toUpperCase()}${requestData['status'].substring(1)}",
                                            style: TextStyle(
                                              color: requestData['status'] ==
                                                  'pending'
                                                  ? Colors.orange
                                                  .shade900 // Darker orange text
                                                  : requestData['status'] ==
                                                  'active'
                                                  ? Colors.blue
                                                  .shade900 // Darker blue text
                                                  : Colors.red
                                                  .shade900, // Darker red text
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    StreamBuilder<DatabaseEvent>(
                                      stream: FirebaseDatabase.instance
                                          .ref("users/$caregiverUid/status")
                                          .onValue,
                                      builder: (context, snapshot) {
                                        final isOnline = snapshot.hasData &&
                                            snapshot.data?.snapshot.value == "online";

                                        return FutureBuilder<DocumentSnapshot>(
                                          future: FirebaseFirestore.instance
                                              .collection('Users')
                                              .doc(caregiverUid)
                                              .get(),
                                          builder: (context, userSnap) {
                                            // Default to asset image
                                            ImageProvider imageProvider = AssetImage(ConstanceData.h10);

                                            if (userSnap.hasData && userSnap.data!.exists) {
                                              final data = userSnap.data!.data() as Map<String, dynamic>;
                                              final profileUrl = data['profileImageUrl'] as String?;
                                              if (profileUrl != null && profileUrl.isNotEmpty) {
                                                imageProvider = NetworkImage(profileUrl);
                                              }
                                            }

                                            return Stack(
                                              alignment: Alignment.bottomRight,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.all(2.0),
                                                  child: CircleAvatar(
                                                    radius: 35,
                                                    backgroundImage: imageProvider,
                                                  ),
                                                ),
                                                if (isOnline)
                                                  Image.asset(
                                                    ConstanceData.h18,
                                                    height: 20,
                                                  ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),

                                  ],
                                ),
                                SizedBox(
                                  height: 5,
                                ),

                                SizedBox(
                                  height: 20,
                                ),
                                Text(
                                  "Description",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                Text(
                                  requestData['description'],

                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                SizedBox(
                                  height: 20,
                                ),
                                Text(
                                  "Days-Time",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: 5,
                                ),
                                Text(
                                  "${requestData['preferredDays'][0]}, ${requestData['preferredDays'][1]} - ${requestData['fromTime']} - ${requestData['toTime']}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                if (requestData['status'] != 'cancelled')...[
                                  TextButton(
                                      onPressed: () {
                                        _showConfirmationDialog(context);
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor:
                                        Colors.red,

                                        // Red text color
                                      ),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child:Text(
                                          'Cancel Request',
                                          style: TextStyle(
                                            decoration: TextDecoration
                                                .underline, // Underline text
                                            fontSize: 16,
                                          ),
                                        ),
                                      )),
                                  SizedBox(
                                    height: 5,
                                  ),
                                ],


                                if(!_isCaregiver)
                                  if (requestData['status'] == 'active')
                                    Column(
                                      children: [
                                        Text(
                                          "Rate the User",
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 10),

                                        // Show rating only if submitted
                                        if (_isSubmitted)
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Your Rating: ",
                                                style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Icon(Icons.star,
                                                  color: Colors.amber),
                                              Text(
                                                "$_userRating",
                                                style: TextStyle(fontSize: 16),
                                              ),
                                            ],
                                          )
                                        else
                                          RatingBar.builder(
                                            initialRating: _userRating,
                                            minRating: 1,
                                            direction: Axis.horizontal,
                                            allowHalfRating: true,
                                            itemCount: 5,
                                            itemPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 4.0),
                                            itemBuilder: (context, _) =>
                                            const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                            ),
                                            onRatingUpdate: (rating) {
                                              setState(() {
                                                _userRating = rating;
                                              });
                                            },
                                          ),

                                        const SizedBox(height: 20),

                                        // Show remark as text if submitted, otherwise show text field
                                        if (_isSubmitted)
                                          Container(
                                            padding: EdgeInsets.all(12),
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              _submittedRemark,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          )
                                        else
                                          MyTextCustomField(
                                            controller: _remarkController,
                                            focusNode: _remarkFocusNode,
                                            click: () {},
                                            height: 50,
                                            maxLines: 1,
                                            labelText: 'Enter your remark',
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter remark.';
                                              }
                                              return null;
                                            },
                                          ),

                                        const SizedBox(height: 20),

                                        // Show button only if feedback is not submitted
                                        if (!_isSubmitted)
                                          Padding(

                                              padding: const EdgeInsets.only(top: 20, bottom: 40),
                                              child:ElevatedButton(
                                                onPressed: _isLoading

                                                    ? null
                                                    : () =>
                                                    _submitFeedback(requestUid, caregiverUid),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.lightBlue,
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 20, vertical: 12),
                                                ),
                                                child: _isLoading
                                                    ? SizedBox(
                                                  width: 24,
                                                  height: 24,
                                                  child:
                                                  CircularProgressIndicator(
                                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                                  )
                                                )
                                                    : Text(
                                                  'Submit',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 16),
                                                ),
                                              )),
                                      ],
                                    )
                                  else
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 240,
                                          height: 200,
                                          decoration: BoxDecoration(
                                            color: Colors.lightBlue
                                                .shade100, // Light blue background
                                            borderRadius: BorderRadius.circular(
                                                16), // Rounded edges
                                          ),
                                          child: Center(
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: Colors
                                                    .blue, // Blue pill background
                                                borderRadius: BorderRadius.circular(
                                                    20), // Rounded pill shape
                                              ),
                                              child: const Text(
                                                'Rate user not available',
                                                style: TextStyle(
                                                  color: Colors.white, // White text
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  // Show Light Blue Box with "Rate user not available"



                                SizedBox(
                                  height: 10,
                                ),
                              ],
                            ),
                            MyButton(
                                key: _submitButtonKey,
                                btnName: "Chat ${data['userInfo']['fullName']}",
                                click: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          MessagesChatScreenAlt(
                                            fullName: requestUser['fullName'],
                                            receiverEmail: requestUser['email'],
                                            receiverID: requestUser['uid'],
                                          )
                                    ),
                                  );
                                })
                          ],
                        ),
                      );
                    }),
              ),
            ),
          )
        ]));
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _remarkController.dispose();
    _scrollController.dispose();
    _remarkFocusNode.dispose();
  }
}
