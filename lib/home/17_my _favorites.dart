// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/home/18_my_favorites_filter.dart';
import 'package:caremate/home/20_my_favorites_map_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class MyFavoritesScreen extends StatefulWidget {
  const MyFavoritesScreen({super.key});

  @override
  State<MyFavoritesScreen> createState() => _MyFavoritesScreenState();
}

class _MyFavoritesScreenState extends State<MyFavoritesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthService _authService = AuthService();

  // Function to remove an item from favorites
  void _removeFromFavourites(String favouriteId) {
    _firestore.collection('favourites').doc(favouriteId).delete();
  }

  @override
  Widget build(BuildContext context) {
    String? currentUserId = _auth.currentUser?.uid;

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 10,
            right: 10,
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

                    /*InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MyFavoritesMapViewScreen(),
                          ),
                        );
                      },
                      child: Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.h32
                            : ConstanceData.dh32,
                        height: 25,
                      ),
                    ),*/
                  ],
                ),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(
                    "My Favorites",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ]),
                SizedBox(
                  height: 30,
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('favourites')
                        .where('favourite.uid',
                            isEqualTo: currentUserId) // Filter by user ID
                        .snapshots(), // Real-time updates
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData) {
                        return const Center(
                            child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.blue),
                        ));
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                            child: Text("No favourites found."));
                      }

                      var favDocs = snapshot.data!.docs;

                      return ListView.builder(
                        itemCount: favDocs.length,
                        itemBuilder: (context, index) {
                          var favDoc = favDocs[index];
                          String favouriteId = favDoc.id;
                          String caregiverUid =
                              favDoc['favourite']['caregiver_uid'];

                          return FutureBuilder<DocumentSnapshot>(
                            future: _firestore
                                .collection('caregiver-info')
                                .doc(caregiverUid)
                                .get(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  !snapshot.hasData) {
                                return const Center(
                                    child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.blue),
                                ));
                              }

                              if (!snapshot.hasData || !snapshot.data!.exists) {
                                return const ListTile(
                                    title: Text("Caregiver not found"));
                              }

                              var caregiver =
                                  snapshot.data!.data() as Map<String, dynamic>;
                              String userUid =
                                  _authService.getCurrentUser()!.uid;

                              return Stack(
                                alignment: Alignment.topLeft,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                CaregiverProfileScollScreen(
                                                    receiverUid: caregiverUid),
                                          ),
                                        );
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
                                                    crossAxisAlignment:
                                                        caregiver['verified'] ==
                                                                true
                                                            ? CrossAxisAlignment
                                                                .end
                                                            : CrossAxisAlignment
                                                                .center,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Column(
                                                        children: [
                                                          Visibility(
                                                            visible: caregiver[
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
                                                          caregiver['verified'] ==
                                                                  true
                                                              ? SizedBox(
                                                                  height: 10)
                                                              : SizedBox(
                                                                  height: 30),
                                                          SizedBox(
                                                              width: 30),
                                                          /*Image.asset(
                                                            ConstanceData.h12,
                                                            height: 30,
                                                          ),*/
                                                        ],
                                                      ),
                                                      SizedBox(width: 30),
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            caregiver['userInfo']
                                                                            [
                                                                            'fullName']
                                                                        .length >
                                                                    24
                                                                ? "${caregiver['userInfo']['fullName'].substring(0, 24)}..."
                                                                : caregiver[
                                                                        'userInfo']
                                                                    [
                                                                    'fullName'],
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .displayLarge!
                                                                .copyWith(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                          ),
                                                          SizedBox(height: 10),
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
                                                                      width: 5),
                                                                  Text(
                                                                    "${caregiver['availabilityData']['locationPreferences']}",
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
                                                          SizedBox(height: 10),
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
                                                                caregiver['userInfo']['address']
                                                                            .length >
                                                                        45
                                                                    ? "${caregiver['userInfo']['address'].substring(0, 45)}..."
                                                                    : caregiver[
                                                                            'userInfo']
                                                                        [
                                                                        'address'],
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .displayLarge!
                                                                    .copyWith(
                                                                      fontSize:
                                                                          10,
                                                                      color: Theme.of(
                                                                              context)
                                                                          .disabledColor,
                                                                    ),
                                                              )
                                                            ],
                                                          ),
                                                          SizedBox(height: 10),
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
                                                                "${caregiver['availabilityData']['workingHours']['start_time']} - "
                                                                "${caregiver['availabilityData']['workingHours']['end_time']}",
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .displayLarge!
                                                                    .copyWith(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          10,
                                                                    ),
                                                              ),
                                                              SizedBox(
                                                                  width: 5),
                                                              Text(
                                                                caregiver['userCare']['count']
                                                                            .length >
                                                                        5
                                                                    ? "Care for ${caregiver['userCare']['count'].substring(0, 4)}+"
                                                                    : "Care for ${caregiver['userCare']['count']}",
                                                                style: Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .displayLarge!
                                                                    .copyWith(
                                                                      fontSize:
                                                                          10,
                                                                      color: Theme.of(
                                                                              context)
                                                                          .disabledColor,
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                          SizedBox(height: 10),
                                                          StreamBuilder<
                                                              QuerySnapshot>(
                                                            stream: FirebaseFirestore
                                                                .instance
                                                                .collection(
                                                                    'user_feedback')
                                                                .where(
                                                                    'caregiver_uid',
                                                                    isEqualTo:
                                                                        caregiverUid)
                                                                .orderBy(
                                                                    'created_at',
                                                                    descending:
                                                                        true)
                                                                .snapshots(),
                                                            builder: (context,
                                                                snapshot) {
                                                              if (snapshot.connectionState ==
                                                                      ConnectionState
                                                                          .waiting &&
                                                                  !snapshot
                                                                      .hasData) {
                                                                return Center(
                                                                    child: Text(
                                                                  "....",
                                                                ));
                                                              }
                                                              if (!snapshot
                                                                      .hasData ||
                                                                  snapshot
                                                                      .data!
                                                                      .docs
                                                                      .isEmpty) {
                                                                return Column(
                                                                  children: [
                                                                    // Show default values if no reviews exist
                                                                    Row(
                                                                      children: [
                                                                        Image.asset(
                                                                            ConstanceData
                                                                                .h16,
                                                                            height:
                                                                                15),
                                                                        Text(
                                                                            "0.0",
                                                                            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                  fontSize: 12,
                                                                                  fontWeight: FontWeight.bold,
                                                                                )),
                                                                        Text(
                                                                            " ( 0 reviews)",
                                                                            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                  fontSize: 12,
                                                                                  color: Theme.of(context).disabledColor,
                                                                                )),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                );
                                                              }

                                                              var remarks =
                                                                  snapshot.data!
                                                                      .docs;

                                                              // Compute total count
                                                              int totalRemarks =
                                                                  remarks
                                                                      .length;

                                                              // Compute overall rating
                                                              double
                                                                  totalRating =
                                                                  0.0;
                                                              for (var doc
                                                                  in remarks) {
                                                                var remarkData = doc
                                                                        .data()
                                                                    as Map<
                                                                        String,
                                                                        dynamic>;
                                                                if (remarkData
                                                                    .containsKey(
                                                                        'rating')) {
                                                                  totalRating +=
                                                                      (remarkData['rating']
                                                                              as num)
                                                                          .toDouble();
                                                                }
                                                              }
                                                              double
                                                                  averageRating =
                                                                  totalRemarks >
                                                                          0
                                                                      ? totalRating /
                                                                          totalRemarks
                                                                      : 0.0;

                                                              return Column(
                                                                children: [
                                                                  // Display overall rating & total remarks
                                                                  Row(
                                                                    children: [
                                                                      Image.asset(
                                                                          ConstanceData
                                                                              .h16,
                                                                          height:
                                                                              15),
                                                                      Text(
                                                                          averageRating.toStringAsFixed(
                                                                              1),
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .displayLarge!
                                                                              .copyWith(
                                                                                fontSize: 12,
                                                                                fontWeight: FontWeight.bold,
                                                                              )),
                                                                      Text(
                                                                          " ( $totalRemarks reviews)",
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .displayLarge!
                                                                              .copyWith(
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
                                              FutureBuilder(
                                                future: FirebaseFirestore
                                                    .instance
                                                    .collection('favourites')
                                                    .where('favourite',
                                                        isEqualTo: {
                                                      'uid': userUid,
                                                      'caregiver_uid':
                                                          caregiverUid
                                                    }).get(),
                                                builder: (context, snapshot) {
                                                  if (snapshot.connectionState ==
                                                          ConnectionState
                                                              .waiting &&
                                                      !snapshot.hasData) {
                                                    return SizedBox.shrink();
                                                  }
                                                  if (snapshot.hasData) {
                                                    bool isFavourite = snapshot
                                                        .data!.docs.isNotEmpty;
                                                    return StatefulBuilder(
                                                      builder:
                                                          (context, setState) {
                                                        return GestureDetector(
                                                          onTap: () async {
                                                            if (isFavourite) {
                                                              if (snapshot
                                                                  .data!
                                                                  .docs
                                                                  .isNotEmpty) {
                                                                var docId =
                                                                    snapshot
                                                                        .data!
                                                                        .docs
                                                                        .first
                                                                        .id;
                                                                await FirebaseFirestore
                                                                    .instance
                                                                    .collection(
                                                                        'favourites')
                                                                    .doc(docId)
                                                                    .delete();
                                                              }
                                                            } else {
                                                              await FirebaseFirestore
                                                                  .instance
                                                                  .collection(
                                                                      'favourites')
                                                                  .add({
                                                                'favourite': {
                                                                  'uid':
                                                                      userUid,
                                                                  'caregiver_uid':
                                                                      caregiverUid
                                                                },
                                                                'created_at':
                                                                    FieldValue
                                                                        .serverTimestamp(),
                                                              });
                                                            }
                                                            setState(() {
                                                              isFavourite =
                                                                  !isFavourite;
                                                            });
                                                          },
                                                          child: Image.asset(
                                                            isFavourite
                                                                ? ConstanceData
                                                                    .h33
                                                                : ConstanceData
                                                                    .h13,
                                                            height: 20,
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  }
                                                  return SizedBox.shrink();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  StreamBuilder<DatabaseEvent>(
                                    stream: FirebaseDatabase.instance
                                        .ref("users/$caregiverUid/status")
                                        .onValue,
                                    builder: (context, statusSnap) {
                                      final isOnline = statusSnap.hasData &&
                                          statusSnap.data?.snapshot.value == "online";

                                      return FutureBuilder<DocumentSnapshot>(
                                        future: FirebaseFirestore.instance
                                            .collection('Users')
                                            .doc(caregiverUid)
                                            .get(),
                                        builder: (context, userSnap) {
                                          // Fallback to h10 asset if no profile URL
                                          ImageProvider avatarImage = AssetImage(ConstanceData.h10);

                                          if (userSnap.hasData && userSnap.data!.exists) {
                                            final data = userSnap.data!.data() as Map<String, dynamic>;
                                            final url = data['profileImageUrl'] as String?;
                                            if (url != null && url.isNotEmpty) {
                                              avatarImage = NetworkImage(url);
                                            }
                                          }

                                          return Stack(
                                            alignment: Alignment.bottomRight,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.all(2.0),
                                                child: CircleAvatar(
                                                  radius: 35, // height 80
                                                  backgroundImage: avatarImage,
                                                ),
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

                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            /*Padding(
              padding: const EdgeInsets.all(10),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MyFavoritesFilterScreen(),
                    ),
                  );
                },
                child: Image.asset(
                  ConstanceData.h34,
                  height: 50,
                ),
              ),
            )*/
          ],
        ),
      ),
    );
  }
}
