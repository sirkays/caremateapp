// ignore_for_file: annotate_overrides, prefer_const_constructors, unnecessary_new, prefer_const_literals_to_create_immutables, file_names

import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/36_find_recommended_map_view.dart';
import 'package:caremate/Find/37_caregiver_profile.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_database/firebase_database.dart' as rtdb;

class FindScreen extends StatefulWidget {
  final AnimationController animationController;
  final String page;

  const FindScreen({super.key, required this.animationController, this.page= "0"});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late ScrollController controller;
  List<firestore.QueryDocumentSnapshot> _filteredCaregivers = [];
  final AuthService _authService = AuthService();
  bool isLoadingSliderDetail = false;
  var sliderImageHieght = 0.0;
  String selectedFilter = 'recommended';
  int _visibleCount = 10;

  void _loadMore() {
    setState(() {
      _visibleCount += 10;
    });
  }
  void initState() {
    _animationController =
        AnimationController(duration: Duration(milliseconds: 0), vsync: this);
    widget.animationController.forward();
    controller = ScrollController(initialScrollOffset: 0.0);

    controller.addListener(() {
      // ignore: unnecessary_null_comparison
      if (context != null) {
        if (controller.offset < 0) {
          _animationController.animateTo(0.0);
        } else if (controller.offset > 0.0 &&
            controller.offset < sliderImageHieght) {
          if (controller.offset < ((sliderImageHieght / 1.5))) {
            _animationController
                .animateTo((controller.offset / sliderImageHieght));
          } else {
            _animationController
                .animateTo((sliderImageHieght / 1.5) / sliderImageHieght);
          }
        }
      }
    });
    loadingSliderDetail();
    super.initState();
  }

  loadingSliderDetail() async {
    setState(() {
      isLoadingSliderDetail = true;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() {
      isLoadingSliderDetail = false;
    });
  }

  String _formatTime12(TimeOfDay time) {
    final hour = time.hourOfPeriod;
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour $period';
  }

  Future<TimeOfDay?> _selectHour12(BuildContext context, TimeOfDay initialTime) async {
    // Convert to 12-hour format
    int initialHour12 = initialTime.hourOfPeriod;
    String initialPeriod = initialTime.hour < 12 ? 'AM' : 'PM';

    // Create state holders
    int selectedHour = initialHour12;
    String selectedPeriod = initialPeriod;

    TimeOfDay? result = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Center(child: Text("Select Hour")),
              content: Container(
                width: double.maxFinite,
                height: 300,
                child: Column(
                  children: [
                    // AM/PM Toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            setStateDialog(() {
                              selectedPeriod = 'AM';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedPeriod == 'AM'
                                  ? const Color(0xFF53C4FE)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "AM",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: selectedPeriod == 'AM'
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        InkWell(
                          onTap: () {
                            setStateDialog(() {
                              selectedPeriod = 'PM';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedPeriod == 'PM'
                                  ? const Color(0xFF53C4FE)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "PM",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: selectedPeriod == 'PM'
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Hour Grid
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.5,
                        ),
                        itemCount: 12,
                        itemBuilder: (context, index) {
                          final hour = index + 1;
                          final isSelected = hour == selectedHour;
                          return InkWell(
                            onTap: () {
                              setStateDialog(() {
                                selectedHour = hour;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF53C4FE)
                                    : Colors.lightBlue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  hour.toString(),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: () {
                    // Convert back to 24-hour format
                    int hour24 = selectedPeriod == 'AM'
                        ? (selectedHour == 12 ? 0 : selectedHour)
                        : (selectedHour == 12 ? 12 : selectedHour + 12);

                    Navigator.pop(context, TimeOfDay(hour: hour24, minute: 0));
                  },
                  child: const Text("OK", style: TextStyle(color: Color(0xFF53C4FE))),
                ),
              ],
            );
          },
        );
      },
    );

    return result;
  }

  // Returns a query based on the selected filter
  Stream<firestore.QuerySnapshot> _getFilteredQuery() {
    firestore.CollectionReference caregivers =
    firestore.FirebaseFirestore.instance.collection('caregiver-info');
    if (selectedFilter == 'recommended*') {
      return caregivers
          .orderBy('rating', descending: true)
          .where('verified', isEqualTo: true)
          .snapshots();
    } else if (selectedFilter == 'nearby*') {
      return caregivers
          .orderBy('distance') // Assume 'distance' is calculated
          .snapshots();
    }else if(selectedFilter == "search"){
      return const Stream.empty();
    }
     else {
      return caregivers.snapshots(); // Fetch all caregivers
    }
  }


  // Function to build caregiver card
  Widget _buildCaregiverCard(Map<String, dynamic> data, userId, userUid) {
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
        padding: const EdgeInsets.all(15),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Column(
              children: [
                Row(
                  crossAxisAlignment: data['verified'] == true
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Visibility(
                          visible: data['verified'] == true,
                          child: Column(
                            children: [
                              Image.asset(
                                ConstanceData.e02,
                                height: 30,
                              ),
                            ],
                          ),
                        ),
                        data['verified'] == true
                            ? SizedBox(height: 10)
                            : SizedBox(height: 30),
                        SizedBox(
                            width: 30)
                        /*Image.asset(
                          ConstanceData.h12,
                          height: 30,
                        ),*/
                      ],
                    ),
                    SizedBox(width: 30),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['userInfo']['fullName'].length > 24
                              ? "${data['userInfo']['fullName'].substring(0, 24)}..."
                              : data['userInfo']['fullName'],
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Image.asset(
                              ConstanceData.e01,
                              height: 18,
                            ),
                            SizedBox(width: 5),
                            Row(
                              children: [
                                Text(
                                  "Preference",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  "${data['availabilityData']['locationPreferences']}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                        fontSize: 10,
                                        color: Theme.of(context).disabledColor,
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
                              ConstanceData.h15,
                              height: 18,
                            ),
                            SizedBox(width: 5),
                            Text(
                              data['userInfo']['address'].length > 35
                                  ? "${data['userInfo']['address'].substring(0, 35)}..."
                                  : data['userInfo']['address'],
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                    fontSize: 10,
                                    color: Theme.of(context).disabledColor,
                                  ),
                            )
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Image.asset(
                              ConstanceData.b5,
                              height: 18,
                            ),
                            SizedBox(width: 5),
                            Text(
                              "${data['availabilityData']['workingHours']['start_time']} - "
                                  "${data['availabilityData']['workingHours']['end_time']}",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                            ),
                            SizedBox(width: 5),
                            Text(
                              data['userCare']['count'].length > 5
                                  ? "Care for ${data['userCare']['count'].substring(0, 4)}+"
                                  : "Care for ${data['userCare']['count']}",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                    fontSize: 10,
                                    color: Theme.of(context).disabledColor,
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        StreamBuilder<firestore.QuerySnapshot>(
                          stream: firestore.FirebaseFirestore.instance
                              .collection('user_feedback')
                              .where('caregiver_uid', isEqualTo: userId)
                              .orderBy('created_at', descending: true)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting && !snapshot.hasData) {
                              return Center(child: Text(
                                "..."
                              ));
                            }
                            if (!snapshot.hasData ||
                                snapshot.data!.docs.isEmpty) {
                              return Column(
                                children: [
                                  // Show default values if no reviews exist
                                  Row(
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

                            // Compute total count
                            int totalRemarks = remarks.length;

                            // Compute overall rating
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
                  ],
                ),
              ],
            ),
            FutureBuilder(
              future: firestore.FirebaseFirestore.instance.collection('favourites').where(
                  'favourite',
                  isEqualTo: {'uid': userUid, 'caregiver_uid': userId}).get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return SizedBox.shrink();
                }
                if (snapshot.hasData) {
                  bool isFavourite = snapshot.data!.docs.isNotEmpty;
                  return StatefulBuilder(
                    builder: (context, setState) {
                      return GestureDetector(
                        onTap: () async {
                          if (isFavourite) {
                            if (snapshot.data!.docs.isNotEmpty) {
                              var docId = snapshot.data!.docs.first.id;
                              await firestore.FirebaseFirestore.instance
                                  .collection('favourites')
                                  .doc(docId)
                                  .delete();
                            }
                          } else {
                            await firestore.FirebaseFirestore.instance
                                .collection('favourites')
                                .add({
                              'favourite': {
                                'uid': userUid,
                                'caregiver_uid': userId
                              },
                              'created_at': firestore.FieldValue.serverTimestamp(),
                            });
                          }
                          setState(() {
                            isFavourite = !isFavourite;
                          });
                        },
                        child: Image.asset(
                          isFavourite ? ConstanceData.h33 : ConstanceData.h13,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    sliderImageHieght = MediaQuery.of(context).size.width * 1.3;
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (BuildContext context, Widget? child) {
        return FadeTransition(
            opacity: widget.animationController,
            child: Transform(
                transform: new Matrix4.translationValues(
                  0.0,
                  40 * (1.0 - widget.animationController.value),
                  0.0,
                ),
                child: Scaffold(
                  body: Padding(
                    padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: MediaQuery.of(context).padding.top + 30,
                        bottom: MediaQuery.of(context).padding.bottom),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Column(
                          children: [
                            widget.page == '1'
                                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Image.asset(
                            AppTheme.isLightTheme
                                ? ConstanceData.h31
                                : ConstanceData.dh31,
                            height: 25,
                          ),
                        ),

                      ],
                    )
                                : SizedBox(),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 30,
                                ),
                                Text(
                                  "Find",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold),
                                ),

                              ],
                            ),
                            SizedBox(
                              height: 20,
                            ),

                            SizedBox(
                              height: 30,
                            ),
                            // Caregiver List
                            Expanded(
                              child: StreamBuilder<firestore.QuerySnapshot>(
                                stream: _getFilteredQuery(),
                                builder: (context, snapshot) {

                                  var caregivers;
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting && !snapshot.hasData) {
                                    return _buildSkeletonList();/*Center(
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                      ),
                                    );*/
                                  }
                                  if (!snapshot.hasData ||
                                      snapshot.data!.docs.isEmpty) {
                                    return Center(
                                        child: Text("No results found"));
                                  }

                                  if (selectedFilter == 'search') {
                                    if (_filteredCaregivers.isEmpty) {
                                      return Center(child: Text("No results found"));
                                    }
                                     caregivers = _filteredCaregivers;
                                  }else{
                                     caregivers = snapshot.data!.docs;
                                  }
                                  final displayedCaregivers = caregivers.take(_visibleCount).toList();
                                  final hasMore = caregivers.length > displayedCaregivers.length;

                                  return ListView.builder(
                                    padding: EdgeInsets.zero,
                                    itemCount: hasMore ? displayedCaregivers.length + 1 : displayedCaregivers.length,
                                    itemBuilder: (context, index) {
                                      if (index >= displayedCaregivers.length) {
                                        return Padding(
                                          padding: EdgeInsets.symmetric(vertical: 16.0),
                                          child: Center(
                                            child: ElevatedButton(
                                              onPressed: _loadMore,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                              ),
                                              child: Text('Load More'),
                                            ),
                                          ),
                                        );
                                      }
                                      var data = caregivers[index].data()
                                          as Map<String, dynamic>;
                                      String userId = caregivers[index].id;
                                      String userUid = _authService
                                          .getCurrentUser()!
                                          .uid; // Get the UID of the user
                                      return Stack(
                                        alignment: Alignment.topLeft,
                                        children: [
                                          Padding(
                                              padding: const EdgeInsets.only(
                                          left:0.0, top: 15.0, right: 0.0, bottom: 15.0),
                                              child: GestureDetector(
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          CaregiverProfileScollScreen(
                                                              receiverUid:
                                                                  userId),
                                                    ),
                                                  );
                                                },
                                                child: _buildCaregiverCard(
                                                    data, userId, userUid),
                                              )),
                                          StreamBuilder<rtdb.DatabaseEvent>(
                                            stream: rtdb.FirebaseDatabase.instance
                                                .ref("users/$userId/status")
                                                .onValue,
                                            builder: (context, statusSnap) {
                                              final isOnline = statusSnap.hasData &&
                                                  statusSnap.data?.snapshot.value == "online";

                                              return FutureBuilder<firestore.DocumentSnapshot>(
                                                future: firestore.FirebaseFirestore.instance
                                                    .collection('Users')
                                                    .doc(userId)
                                                    .get(),
                                                builder: (context, userSnap) {
                                                  // Default to your h10 asset
                                                  ImageProvider imageProvider = AssetImage(ConstanceData.h10);
                                                  String? profileUrl;
                                                  if (userSnap.hasData && userSnap.data!.exists) {
                                                    final data = userSnap.data!.data() as Map<String, dynamic>;
                                                    profileUrl = data['profileImageUrl'];
                                                    if (profileUrl != null && profileUrl.isNotEmpty) {
                                                      imageProvider = NetworkImage(profileUrl);
                                                    }
                                                  }

                                                  return Stack(
                                                    alignment: Alignment.bottomRight,
                                                    children: [
                                                      // Circular avatar for the profile image
                                                      ClipOval(
                                                        child: profileUrl != null && profileUrl.isNotEmpty
                                                            ? CachedNetworkImage(
                                                          imageUrl: profileUrl,
                                                          width: 70,
                                                          height: 70,
                                                          fit: BoxFit.cover,
                                                          placeholder: (context, url) => Shimmer.fromColors(
                                                            baseColor: Colors.grey[300]!,
                                                            highlightColor: Colors.grey[100]!,
                                                            child: Container(
                                                              width: 70,
                                                              height: 70,
                                                              color: Colors.grey[300],
                                                            ),
                                                          ),
                                                          errorWidget: (context, url, error) =>
                                                              Image.asset(
                                                                ConstanceData.h10,
                                                                width: 70,
                                                                height: 70,
                                                                fit: BoxFit.cover,
                                                              ),
                                                        )
                                                            : Image.asset(
                                                          ConstanceData.h10,
                                                          width: 70,
                                                          height: 70,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),

                                                      // Online status badge
                                                      if (isOnline)
                                                        Positioned(
                                                          right: -1,
                                                          bottom: -1,
                                                          child: CircleAvatar(
                                                            radius: 10,
                                                            backgroundColor: Colors.white,
                                                            child: Image.asset(
                                                              ConstanceData.h18,
                                                              height: 20,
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
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: GestureDetector(
                            onTap: () {
                              _showFilterPopup(context, (filteredCaregivers, filterType) {
                                setState(() {
                                  _filteredCaregivers = filteredCaregivers;
                                  selectedFilter = filterType;
                                });
                              });
                            },
                            child: Image.asset(
                              ConstanceData.h34,
                              height: 55,
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                )));
      },
    );
  }
  void showTopSnackBar(BuildContext context, String message) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 10, // Position below status bar
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  spreadRadius: 1,
                  offset: Offset(0, 2),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.white, size: 18),
                  onPressed: () => overlayEntry.remove(),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    // Auto dismiss after 3 seconds
    Future.delayed(Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }

  void _showFilterPopup(
      BuildContext context,
      Function(List<firestore.QueryDocumentSnapshot>, String) onFilterApplied,
      ) {
    TimeOfDay? selectedStartTime;
    TimeOfDay? selectedEndTime;
    double selectedRating = 1.0;
    String selectedLocation = "Anywhere";

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ), // <-- fixed: comma here
      isScrollControlled:
      true, // optional: allows the bottom sheet to expand if content is larger or keyboard appears
      builder: (BuildContext context) {
        return Padding(
          // When using isScrollControlled: true, wrap with SafeArea + SingleChildScrollView
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Select Filter",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),

                      // Start Time Picker
                      ListTile(
                        leading: Icon(Icons.access_time, color: Colors.blue),
                        title: Text(
                          selectedStartTime == null
                              ? "Select Start Time"
                              : "Start Time: ${_formatTime12(selectedStartTime!)}",
                        ),
                        onTap: () async {
                          TimeOfDay? pickedTime = await _selectHour12(
                            context,
                            selectedStartTime ?? const TimeOfDay(hour: 9, minute: 0),
                          );
                          if (pickedTime != null) {
                            setState(() {
                              selectedStartTime = pickedTime;
                              // Optionally: if endTime exists and is before startTime, reset it
                              if (selectedEndTime != null &&
                                  _timeOfDayToMinutes(pickedTime) >=
                                      _timeOfDayToMinutes(selectedEndTime!)) {
                                selectedEndTime = null;
                              }
                            });
                          }
                        },
                      ),

                      // End Time Picker
                      ListTile(
                        leading: Icon(Icons.timer_off, color: Colors.blue),
                        title: Text(
                          selectedEndTime == null
                              ? "Select End Time"
                              : "End Time: ${_formatTime12(selectedEndTime!)}",
                        ),
                        onTap: () async {
                          TimeOfDay? pickedTime = await _selectHour12(
                            context,
                            selectedEndTime ?? const TimeOfDay(hour: 17, minute: 0),
                          );
                          if (pickedTime != null) {
                            setState(() {
                              // Optionally: ensure pickedTime is after selectedStartTime
                              if (selectedStartTime != null &&
                                  _timeOfDayToMinutes(pickedTime) <=
                                      _timeOfDayToMinutes(selectedStartTime!)) {
                                // show some message or ignore, here we just reset end time
                                // You could also show a SnackBar saying “End time must be after start time”
                                selectedEndTime = null;
                                // Example: show a SnackBar:
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        "End time must be after the start time."),
                                  ),
                                );
                              } else {
                                selectedEndTime = pickedTime;
                              }
                            });
                          }
                        },
                      ),

                      // Location Preference
                      ListTile(
                        leading: Icon(Icons.location_on, color: Colors.blue),
                        title: Text(
                          "Location Preference:",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: DropdownMenu<String>(
                          width: MediaQuery.of(context).size.width - 30,
                          initialSelection: selectedLocation,
                          textStyle: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                          dropdownMenuEntries: const [
                            DropdownMenuEntry(
                                value: "Within City", label: 'Within City'),
                            DropdownMenuEntry(value: "Nearby", label: 'Nearby'),
                            DropdownMenuEntry(value: "Anywhere", label: 'Anywhere'),
                          ],
                          onSelected: (value) {
                            if (value != null) {
                              setState(() {
                                selectedLocation = value;
                              });
                            }
                          },
                        ),
                      ),
                      // Display current selection below title if desired:
                      if (selectedLocation.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            "Selected: $selectedLocation",
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ),

                      // Rating Filter
                      ListTile(
                        leading: Icon(Icons.star, color: Colors.blue),
                        title: Text(
                          "Minimum Rating: ${selectedRating.toStringAsFixed(1)}",
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        subtitle: DropdownMenu<double>(
                          width: MediaQuery.of(context).size.width - 30,
                          initialSelection: selectedRating,
                          textStyle: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                          dropdownMenuEntries: const [
                            DropdownMenuEntry(value: 1.0, label: '1.0'),
                            DropdownMenuEntry(value: 2.0, label: '2.0'),
                            DropdownMenuEntry(value: 3.0, label: '3.0'),
                            DropdownMenuEntry(value: 4.0, label: '4.0'),
                            DropdownMenuEntry(value: 5.0, label: '5.0'),
                          ],
                          onSelected: (value) {
                            if (value != null) {
                              setState(() {
                                selectedRating = value;
                              });
                            }
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Apply Filter Button
                      InkWell(
                        onTap: () {
                          if (selectedStartTime != null &&
                              selectedEndTime != null) {
                            // Optionally: final check that end > start
                            if (_timeOfDayToMinutes(selectedEndTime!) <=
                                _timeOfDayToMinutes(selectedStartTime!)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      "End time must be after the start time."),
                                ),
                              );
                              return;
                            }
                            getFilteredCaregivers(
                              selectedStartTime!,
                              selectedEndTime!,
                              selectedRating,
                              selectedLocation,
                            ).then((caregivers) {
                              onFilterApplied(caregivers, 'search');
                              Navigator.pop(context);
                            }).catchError((error) {
                              // handle error from getFilteredCaregivers
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                  Text("Error applying filter: $error"),
                                ),
                              );
                            });
                          } else {
                            // showTopSnackBar: check correct usage in your project
                            // If you use a third-party top snackbar, ensure correct call signature.
                            // Here I use ScaffoldMessenger as a simpler built-in fallback:
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "Please select both a valid start and end time."),
                              ),
                            );
                          }
                        },
                        child: Container(
                          height: 40,
                          width: 130,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius:
                            BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "Apply Filter",
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Helper: convert TimeOfDay to total minutes since midnight, for comparison.
  int _timeOfDayToMinutes(TimeOfDay t) => t.hour * 60 + t.minute;



  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: 3, // Show 3 skeleton cards
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(left:0.0, top: 15.0, right: 0.0, bottom: 15.0),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Stack(
              alignment: Alignment.topLeft,
              children: [
                // Card background
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(15)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    // Verified badge skeleton
                                    Container(
                                      width: 30,
                                      height: 30,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 10),
                                    // Experience icon skeleton
                                    Container(
                                      width: 30,
                                      height: 30,
                                      color: Colors.grey,
                                    ),
                                  ],
                                ),
                                SizedBox(width: 30),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Name skeleton
                                      Container(
                                        width: double.infinity,
                                        height: 16,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 10),
                                      // Preference skeleton
                                      Container(
                                        width: 120,
                                        height: 14,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 10),
                                      // Address skeleton
                                      Container(
                                        width: double.infinity,
                                        height: 14,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 10),
                                      // Working hours skeleton
                                      Container(
                                        width: 180,
                                        height: 14,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 10),
                                      // Rating skeleton
                                      Container(
                                        width: 100,
                                        height: 14,
                                        color: Colors.grey,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Favorite icon skeleton
                        Container(
                          width: 20,
                          height: 20,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ),
                // Profile image skeleton
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  Future<List<String>> getTopRatedCaregivers(double minRating) async {
    // 1. Query feedback with rating >= minRating
    firestore.QuerySnapshot userFeedbackSnapshot = await firestore.FirebaseFirestore.instance
        .collection('user_feedback')
        .where('rating', isGreaterThanOrEqualTo: minRating)
        .get();

    // 2. Extract caregiver IDs from feedback documents, deduplicating via Set
    final Set<String> caregiverIdSet = userFeedbackSnapshot.docs
        .map((doc) => doc['caregiver_uid'] as String)
        .toSet();
    // 3. If none found AND minRating == 1.0, return all caregivers
    if (caregiverIdSet.isEmpty && minRating == 1.0) {
      // Fetch all ACTIVE caregivers only
      firestore.QuerySnapshot allCaregiversSnapshot =
      await firestore.FirebaseFirestore.instance
          .collection('caregiver-info')
          .where('active', isEqualTo: true)
          .get();

      final List<String> allCaregiverIds = allCaregiversSnapshot.docs
          .map((doc) => doc.id)
          .toList();

      return allCaregiverIds;
    }

    // 4. Otherwise, return the (possibly empty) list from feedback
    return caregiverIdSet.toList();
  }





  Future<List<firestore.QueryDocumentSnapshot>> getFilteredCaregivers(
      TimeOfDay startTime,
      TimeOfDay endTime,
      double minRating,
      String selectedLocation,
      ) async {
    List<String> topRatedCaregivers = await getTopRatedCaregivers(minRating);
    if (topRatedCaregivers.isEmpty) {
      return [];
    }

    String formattedStartTime =
        "${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}";
    String formattedEndTime =
        "${endTime.hour}:${endTime.minute.toString().padLeft(2, '0')}";

    // Build Firestore query using the firestore prefix:
    firestore.CollectionReference caregiversRef =
    firestore.FirebaseFirestore.instance.collection('caregiver-info');

    firestore.Query query = caregiversRef
        .where(firestore.FieldPath.documentId, whereIn: topRatedCaregivers);

    if (selectedLocation != "Anywhere") {
      query = query.where(
          "availabilityData.locationPreferences", isEqualTo: selectedLocation);
    }

    firestore.QuerySnapshot snapshot = await query.get();

    List<firestore.QueryDocumentSnapshot> filteredDocs = snapshot.docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      if (data['availabilityData'] == null) return false;

      final Map<String, dynamic> workingHours =
      data['availabilityData']['workingHours'] as Map<String, dynamic>;

      // Extract hours from stored time strings
      int docStartHour = int.parse(workingHours['start_time'].split(':')[0]);
      int docEndHour = int.parse(workingHours['end_time'].split(':')[0]);

      // Convert selected times to 24-hour format hours
      int filterStartHour = startTime.hour;
      int filterEndHour = endTime.hour;
      // Check if caregiver's availability covers the requested time range
      return (docStartHour <= filterStartHour) && (docEndHour >= filterEndHour);
    }).toList();
    return filteredDocs;
  }



// Helper function to convert "HH:MM" string to minutes since midnight
  int _convertTimeStringToMinutes(String time) {
    List<String> parts = time.split(':');
    int hours = int.parse(parts[0]);
    int minutes = int.parse(parts[1]);
    return (hours * 60) + minutes;
  }


}
