// ignore_for_file: prefer_const_constructors, file_names

import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/More/86_more_my_post_detail.dart';
import 'package:caremate/More/make_payment.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart' as database;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class MoreMyPostScreen extends StatefulWidget {
  final String page;
  const MoreMyPostScreen({super.key, this.page = "1"});

  @override
  State<MoreMyPostScreen> createState() => _MoreMyPostScreenState();
}

class _MoreMyPostScreenState extends State<MoreMyPostScreen> {
  final AuthService _authService = AuthService();
  final Map<String, String> _profileImageCache = {};

  String selectedFilter = "active";
  bool isLoading = false;
  int _visibleCount = 3;
  bool _hasMore = true;

  void _loadMore() {
    setState(() {
      _visibleCount += 3;
    });
  }

  Future<void> _handleTap(docUid) async {
    setState(() {
      isLoading = true;
    });

    //String? requestId = await getRequestId(userId, currentUid);

    setState(() {
      isLoading = false;
    });

    if (docUid != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RequestManagerScreen(
            requestId: docUid,
            page: widget.page,
          ),
        ),
      );
    } else {
      // Handle the null requestId case
    }
  }
  Future<bool> checkIfSubscriptionExpired() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;

    final userDoc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists) {
      return true; // Treat as expired if no document
    }

    var data = userDoc.data()!;
    if (data['userType'] == 'giver') {
      return false; // Givers have an unexpired subscription
    }

    if (!data.containsKey('userSubscriptionExpireDate')) {
      return true; // Treat as expired if no date
    }

    final expiryTimestamp = data['userSubscriptionExpireDate'];
    if (expiryTimestamp == null) return true;

    DateTime expiryDate = expiryTimestamp.toDate();
    return expiryDate.isBefore(DateTime.now());
  }

  Stream<QuerySnapshot> _getFilteredQuery() {
    String uid = _authService.getCurrentUser()!.uid;
    CollectionReference requests =
        FirebaseFirestore.instance.collection('requests');

    // Query where receiverUid matches or senderUid matches
    Query query = requests.where(Filter.or(
      Filter("receiverUid", isEqualTo: uid),
      Filter("senderUid", isEqualTo: uid),
    ));

    // Apply additional filtering based on selectedFilter
    if (selectedFilter == 'active') {
      query = query.where("status", isEqualTo: "active");
    } else if (selectedFilter == 'pending') {
      query = query.where("status", isEqualTo: "pending");
    } else if (selectedFilter == "cancelled") {
      query = query.where("status", isEqualTo: "cancelled");
    }
    // Return the filtered query as a stream
    return query.snapshots();
  }

  String formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate(); // Convert Timestamp to DateTime
    return DateFormat("EEE, MMM d").format(dateTime); // Format the date
  }

  Future<String?> getRequestId(String requestUid, String senderUid) async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('requests')
        .where('receiverUid', isEqualTo: requestUid)
        .where('senderUid', isEqualTo: senderUid)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return querySnapshot
          .docs.first.id; // Return the first matching document ID
    } else {
      return null; // Return null if no matching document is found
    }
  }

  // Helper to get profile image URL with caching
  Future<String?> _getProfileImageUrl(String userId) async {
    if (_profileImageCache.containsKey(userId)) {
      return _profileImageCache[userId];
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(userId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final url = data['profileImageUrl'] as String?;
        if (url != null && url.isNotEmpty) {
          _profileImageCache[userId] = url;
          return url;
        }
      }
    } catch (e) {
      print('Error fetching profile image: $e');
    }

    return null;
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
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    widget.page == '1'
                        ? InkWell(
                            onTap: () => Navigator.pop(context),
                            child: Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.h31
                                  : ConstanceData.dh31,
                              height: 25,
                            ),
                          )
                        : SizedBox(),
                    Text(
                      "My Requests",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      width: 30,
                    ),
                  ],
                ),
                SizedBox(
                  height: 15,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedFilter = 'active';
                        });
                      },
                      child: Text(
                        "Active",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 12,
                                  color: selectedFilter == 'active'
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).disabledColor,
                                ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedFilter = 'pending';
                        });
                      },
                      child: Text(
                        "Pending",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 12,
                                  color: selectedFilter == 'pending'
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).disabledColor,
                                ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedFilter = 'cancelled';
                        });
                      },
                      child: Text(
                        "Closed",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 12,
                                  color: selectedFilter == 'cancelled'
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).disabledColor,
                                ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 8,
                ),
                SizedBox(
                  height: 30,
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: _getFilteredQuery(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData) {
                      // Wrapped in Expanded
                      return Expanded(child: _buildSkeletonList());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      // Wrapped in Expanded so it centers properly in the remaining space
                      return Expanded(child: Center(child: Text("No results found")));
                    }

                    var requests = snapshot.data!.docs;
                    final displayCount = min(_visibleCount, requests.length);
                    _hasMore = requests.length > _visibleCount;

                    return Expanded(
                        child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: _hasMore ? displayCount + 1 : displayCount,
                            itemBuilder: (context, index) {
                              if (index == displayCount) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16.0),
                                  child: Center(
                                    child: ElevatedButton(
                                      onPressed: _loadMore,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                      child: Text('Load More'),
                                    ),
                                  ),
                                );
                              }
                              var data = requests[index].data()
                                  as Map<String, dynamic>;
                              String userId = requests[index]['receiverUid'];
                              String docUid = requests[index].id;

                              String currentUid =
                                  _authService.getCurrentUser()!.uid;
                              List<String> preferredDays = List<String>.from(
                                  data['preferredDays'] ?? []);

                              Map<String, String> dayMap = {
                                "Mon": "M",
                                "Tue": "T",
                                "Wed": "W",
                                "Thu": "T",
                                "Fri": "F",
                                "Sat": "S",
                                "Sun": "S",
                              };

                              List<String> allDays = [
                                "Mon",
                                "Tue",
                                "Wed",
                                "Thu",
                                "Fri",
                                "Sat",
                                "Sun"
                              ];

                              return StreamBuilder<DocumentSnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('Users')
                                    .doc(userId)
                                    .snapshots(), // Stream for real-time updates
                                builder: (context, userSnapshot) {
                                  if (userSnapshot.connectionState ==
                                          ConnectionState.waiting &&
                                      !snapshot.hasData) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Center(
                                        /*child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.blue),
                                        ),*/
                                      ),
                                    );
                                  }
                                  if (!userSnapshot.hasData ||
                                      !userSnapshot.data!.exists) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text("User not found"),
                                    );
                                  }

                                  var userData = userSnapshot.data!.data()
                                      as Map<String, dynamic>;

                                  return StreamBuilder<DocumentSnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('caregiver-info')
                                          .doc(userId)
                                          .snapshots(), // Stream for real-time caregiver info
                                      builder: (context, caregiverSnapshot) {
                                        if (caregiverSnapshot.connectionState ==
                                                ConnectionState.waiting &&
                                            !snapshot.hasData) {
                                          return Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Center(
                                              /*child: CircularProgressIndicator(
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(Colors.blue),
                                              ),*/
                                            ),
                                          );
                                        }
                                        var caregiverData;
                                        if (caregiverSnapshot.hasData &&
                                            caregiverSnapshot.data!.exists) {
                                          caregiverData =
                                              caregiverSnapshot.data!.data()
                                                  as Map<String, dynamic>;
                                        } else {
                                          return Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Center(
                                                child:
                                                    Text("No caregiver data")),
                                          );
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.all(5.0),
                                          child: InkWell(
                                            onTap: () {
                                            },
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
                                                color:
                                                    Theme.of(context).cardColor,
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(15)),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                child: Column(
                                                  children: [
                                                    Row(
                                                      children: [
                                                        StreamBuilder<
                                                            database
                                                            .DatabaseEvent>(
                                                          stream: database
                                                              .FirebaseDatabase
                                                              .instance
                                                              .ref(
                                                                  "users/$userId/status")
                                                              .onValue,
                                                          builder: (context,
                                                              statusSnap) {
                                                            final isOnline = statusSnap
                                                                    .hasData &&
                                                                statusSnap
                                                                        .data
                                                                        ?.snapshot
                                                                        .value ==
                                                                    "online";

                                                            return FutureBuilder<String?>(
                                                              future: _getProfileImageUrl(userId),
                                                              builder: (context, imageSnapshot) {
                                                                return Stack(
                                                                  alignment: Alignment.bottomRight,
                                                                  children: [
                                                                    Padding(
                                                                      padding: const EdgeInsets.all(2.0),
                                                                      child: _buildProfileImage(imageSnapshot),
                                                                    ),
                                                                    if (isOnline)
                                                                      Positioned(
                                                                        right: 4,
                                                                        bottom: 4,
                                                                        child: CircleAvatar(
                                                                          radius: 10,
                                                                          backgroundColor: Colors.white,
                                                                          child: Image.asset(
                                                                            ConstanceData.h18,
                                                                            height: 16,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                  ],
                                                                );
                                                              },
                                                            );
                                                          },
                                                        ),
                                                        SizedBox(
                                                          width: 10,
                                                        ),
                                                        Text(
                                                            data['description']
                                                                        .length >
                                                                    35
                                                                ? "${data['description'].substring(0, 35)}..."
                                                                : data[
                                                                    'description'],
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .displayLarge!
                                                                .copyWith(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold))
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 5,
                                                    ),
                                                    Divider(),
                                                    SizedBox(
                                                      height: 10,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Image.asset(
                                                          ConstanceData.b31,
                                                          height: 15,
                                                        ),
                                                        SizedBox(
                                                          width: 10,
                                                        ),
                                                        Text(
                                                            userData['fullName']
                                                                        .length >
                                                                    45
                                                                ? "${userData['fullName'].substring(0, 45)}..."
                                                                : userData[
                                                                    'fullName'],
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .displayLarge!
                                                                .copyWith(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold)),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 10,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Image.asset(
                                                          ConstanceData.b32,
                                                          height: 15,
                                                        ),
                                                        SizedBox(
                                                          width: 10,
                                                        ),
                                                        Text(
                                                            caregiverData['userInfo']
                                                                            [
                                                                            'address']
                                                                        .length >
                                                                    35
                                                                ? "${caregiverData['userInfo']['address'].substring(0, 35)}..."
                                                                : caregiverData[
                                                                        'userInfo']
                                                                    ['address'],
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .displayLarge!
                                                                .copyWith(
                                                                  fontSize: 12,
                                                                )),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 10,
                                                    ),
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Image.asset(
                                                          ConstanceData.b33,
                                                          height: 15,
                                                        ),
                                                        SizedBox(
                                                          width: 10,
                                                        ),
                                                        Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text("CREATED",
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
                                                                        color: Theme.of(context)
                                                                            .disabledColor)),
                                                            SizedBox(
                                                              height: 5,
                                                            ),
                                                            Text(
                                                                formatTimestamp(
                                                                    data[
                                                                        'createdAt']),
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .displayLarge!
                                                                    .copyWith(
                                                                      fontSize:
                                                                          12,
                                                                    )),
                                                          ],
                                                        ),
                                                        SizedBox(
                                                          width: 40,
                                                        ),
                                                        Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text("Hours",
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
                                                                        color: Theme.of(context)
                                                                            .disabledColor)),
                                                            SizedBox(
                                                              height: 5,
                                                            ),
                                                            Text(
                                                                "${data['fromTime']} - ${data['toTime']}",
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .displayLarge!
                                                                    .copyWith(
                                                                      fontSize:
                                                                          12,
                                                                    )),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 10,
                                                    ),
                                                    Row(
                                                      children:
                                                          allDays.expand((day) {
                                                        bool isSelected =
                                                            preferredDays
                                                                .contains(day);
                                                        return [
                                                          Container(
                                                            height: 20,
                                                            width: 20,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: isSelected
                                                                  ? HexColor(
                                                                      "0EAD69") // Green for selected days
                                                                  : (AppTheme
                                                                          .isLightTheme
                                                                      ? HexColor(
                                                                          "#F0F0F0")
                                                                      : HexColor(
                                                                          "#8E8E93")), // Default color
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .all(Radius
                                                                          .circular(
                                                                              5)),
                                                            ),
                                                            child: Center(
                                                              child: Text(
                                                                dayMap[day] ??
                                                                    "",
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .displayLarge!
                                                                    .copyWith(
                                                                      fontSize:
                                                                          10,
                                                                      color: isSelected
                                                                          ? Colors
                                                                              .white
                                                                          : Theme.of(context)
                                                                              .disabledColor,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                              ),
                                                            ),
                                                          ),
                                                          SizedBox(width: 10),
                                                        ];
                                                      }).toList(),
                                                    ),
                                                    SizedBox(
                                                      height: 15,
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SizedBox(
                                                          width: 20,
                                                        ),
                                                        FutureBuilder<bool>(
                                                          future: checkIfSubscriptionExpired(),
                                                          builder: (context, snapshot) {
                                                            if (snapshot.connectionState ==
                                                                ConnectionState.waiting) {
                                                              return Center(); /*const CircularProgressIndicator(
                                                                valueColor:
                                                                AlwaysStoppedAnimation<Color>(Colors.blue),
                                                              );*/
                                                            }

                                                            bool isSubscriptionExpired =
                                                                snapshot.data ?? true;

                                                            return Row(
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
                                                                    onTap: () async {
                                                                      await _handleTap(
                                                                          docUid);
                                                                    },
                                                                    child: Container(
                                                                      height: 35,
                                                                      width: 120,
                                                                      decoration:
                                                                      BoxDecoration(
                                                                        color: AppTheme
                                                                            .isLightTheme
                                                                            ? HexColor(
                                                                            "53D0EC")
                                                                            : HexColor(
                                                                            "53D0EC"),
                                                                        borderRadius: BorderRadius
                                                                            .all(Radius
                                                                            .circular(
                                                                            10)),
                                                                      ),
                                                                      child: Center(
                                                                        child: isLoading
                                                                            ? Container()/*CircularProgressIndicator(
                                                                          color: Colors
                                                                              .white,
                                                                          strokeWidth:
                                                                          1.0,
                                                                        )*/
                                                                            : Text(
                                                                          "View",
                                                                          style: Theme.of(
                                                                              context)
                                                                              .textTheme
                                                                              .displayLarge!
                                                                              .copyWith(
                                                                              fontSize: 10,
                                                                              color: Colors.white,
                                                                              fontWeight: FontWeight.bold),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ]
                                                              ],
                                                            );
                                                          },
                                                        ),

                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 5,
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      });
                                },
                              );
                            }));
                  },
                ),
              ],
            ),
            /*Image.asset(
              ConstanceData.b52,
              height: 80,
            )*/
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage(AsyncSnapshot<String?> snapshot) {
    final imageUrl = snapshot.data;
    final isLoading = snapshot.connectionState == ConnectionState.waiting;

    return ClipOval(
      child: SizedBox(
        width: 80,
        height: 80,
        child: imageUrl != null
            ? CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              color: Colors.grey[300],
            ),
          ),
          errorWidget: (context, url, error) => Image.asset(
            ConstanceData.h10,
            fit: BoxFit.cover,
          ),
        )
            : isLoading
            ? Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            color: Colors.grey[300],
          ),
        )
            : Image.asset(
          ConstanceData.h10,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: 3, // Show 3 skeleton cards
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(5.0),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    // Top row with profile and description
                    Row(
                      children: [
                        // Profile image skeleton
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(width: 10),
                        // Description skeleton
                        Container(
                          width: 200,
                          height: 16,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    SizedBox(height: 5),

                    // Divider skeleton
                    Container(
                      height: 1,
                      width: double.infinity,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 10),

                    // Full name row
                    Row(
                      children: [
                        // Icon skeleton
                        Container(
                          width: 15,
                          height: 15,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 10),
                        // Name skeleton
                        Container(
                          width: 150,
                          height: 14,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),

                    // Address row
                    Row(
                      children: [
                        // Icon skeleton
                        Container(
                          width: 15,
                          height: 15,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 10),
                        // Address skeleton
                        Container(
                          width: 180,
                          height: 14,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),

                    // Date and time row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon skeleton
                        Container(
                          width: 15,
                          height: 15,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 10),

                        // Date column
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // "CREATED" label skeleton
                            Container(
                              width: 60,
                              height: 12,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 5),
                            // Date value skeleton
                            Container(
                              width: 80,
                              height: 12,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                        SizedBox(width: 40),

                        // Time column
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // "Hours" label skeleton
                            Container(
                              width: 40,
                              height: 12,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 5),
                            // Time value skeleton
                            Container(
                              width: 100,
                              height: 12,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 10),

                    // Days row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(7, (index) {
                        return Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 15),

                    // Button row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Button skeleton
                        Container(
                          height: 35,
                          width: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
