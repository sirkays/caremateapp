// ignore_for_file: annotate_overrides, prefer_const_constructors, unnecessary_new, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/36_find_recommended_map_view.dart';
import 'package:caremate/Find/37_caregiver_profile.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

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
  List<QueryDocumentSnapshot> _filteredCaregivers = [];
  final AuthService _authService = AuthService();
  bool isLoadingSliderDetail = false;
  var sliderImageHieght = 0.0;
  String selectedFilter = 'recommended';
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

  // Returns a query based on the selected filter
  Stream<QuerySnapshot> _getFilteredQuery() {
    CollectionReference caregivers =
    FirebaseFirestore.instance.collection('caregiver-info');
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
                        Image.asset(
                          ConstanceData.h12,
                          height: 30,
                        ),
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
                              data['userInfo']['address'].length > 45
                                  ? "${data['userInfo']['address'].substring(0, 45)}..."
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
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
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
              future: FirebaseFirestore.instance.collection('favourites').where(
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
                              await FirebaseFirestore.instance
                                  .collection('favourites')
                                  .doc(docId)
                                  .delete();
                            }
                          } else {
                            await FirebaseFirestore.instance
                                .collection('favourites')
                                .add({
                              'favourite': {
                                'uid': userUid,
                                'caregiver_uid': userId
                              },
                              'created_at': FieldValue.serverTimestamp(),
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

                        /*Image.asset(
                  AppTheme.isLightTheme
                      ? ConstanceData.b41
                      : ConstanceData.db41,
                  height: 40,
                ),*/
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
                            /*Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedFilter = 'recommended';
                                    });
                                  },
                                  child: Text(
                                    "Recommended",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 12,
                                          color: selectedFilter == 'recommended'
                                              ? Theme.of(context).primaryColor
                                              : Theme.of(context).disabledColor,
                                        ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedFilter = 'nearby';
                                    });
                                  },
                                  child: Text(
                                    "Nearby",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 12,
                                          color: selectedFilter == 'nearby'
                                              ? Theme.of(context).primaryColor
                                              : Theme.of(context).disabledColor,
                                        ),
                                  ),
                                ),
                              ],
                            ),*/
                            /*SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 80),
                                  child: Container(
                                    height: 2,
                                    width: 40,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                )
                              ],
                            ),*/
                            SizedBox(
                              height: 30,
                            ),
                            // Caregiver List
                            Expanded(
                              child: StreamBuilder<QuerySnapshot>(
                                stream: _getFilteredQuery(),
                                builder: (context, snapshot) {

                                  var caregivers;
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting && !snapshot.hasData) {
                                    return Center(
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                      ),
                                    );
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





                                  return ListView.builder(
                                    padding: EdgeInsets.zero,
                                    itemCount: caregivers.length,
                                    itemBuilder: (context, index) {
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
                                              padding: const EdgeInsets.all(18),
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
                                          StreamBuilder<DatabaseEvent>(
                                            stream: FirebaseDatabase.instance
                                                .ref("users/$userId/status")
                                                .onValue,
                                            builder: (context, statusSnap) {
                                              final isOnline = statusSnap.hasData &&
                                                  statusSnap.data?.snapshot.value == "online";

                                              return FutureBuilder<DocumentSnapshot>(
                                                future: FirebaseFirestore.instance
                                                    .collection('Users')
                                                    .doc(userId)
                                                    .get(),
                                                builder: (context, userSnap) {
                                                  // Default to your h10 asset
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
                                                      // Circular avatar for the profile image
                                                      CircleAvatar(
                                                        radius: 35,
                                                        backgroundImage: imageProvider,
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

  void _showFilterPopup(BuildContext context, Function(List<QueryDocumentSnapshot>, String) onFilterApplied) {
    TimeOfDay? selectedStartTime;
    TimeOfDay? selectedEndTime;
    double selectedRating = 3.0;
    String selectedLocation = "Anywhere";

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Select Filter",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Divider(),


                  ListTile(
                    leading: Icon(Icons.access_time, color: Colors.blue),
                    title: Text(selectedStartTime == null
                        ? "Select Start Time"
                        : "Start Time: ${selectedStartTime!.format(context)}"),
                    onTap: () async {
                      TimeOfDay? pickedTime = await showTimePicker(
                        context: context,
                        initialTime: selectedStartTime ?? TimeOfDay.now(),
                        builder: (BuildContext context, Widget? child) {
                          return Theme(
                            data: ThemeData.light().copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: Colors.lightBlue, // Button color
                                onPrimary: Colors.white, // Text color on button
                                surface: Colors.white70, // Background color for dialog
                              ),
                              timePickerTheme: TimePickerThemeData(
                                dialBackgroundColor: Colors.lightBlue.shade50,
                                hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
                                states.contains(MaterialState.selected)
                                    ? Colors.black // Selected time color
                                    : Colors.black),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (pickedTime != null) {
                        setState(() {
                          selectedStartTime = pickedTime;
                        });
                      }
                    },
                  ),

// End Time Picker
                  ListTile(
                    leading: Icon(Icons.timer_off, color: Colors.blue),
                    title: Text(selectedEndTime == null
                        ? "Select End Time"
                        : "End Time: ${selectedEndTime!.format(context)}"),
                    onTap: () async {
                      TimeOfDay? pickedTime = await showTimePicker(
                        context: context,
                        initialTime: selectedEndTime ?? TimeOfDay.now(),
                        builder: (BuildContext context, Widget? child) {
                          return Theme(
                            data: ThemeData.light().copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: Colors.lightBlue, // Button color
                                onPrimary: Colors.white, // Text color on button
                                surface: Colors.white70, // Background color for dialog
                              ),
                              timePickerTheme: TimePickerThemeData(
                                dialBackgroundColor: Colors.lightBlue.shade50,
                                hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
                                states.contains(MaterialState.selected)
                                    ? Colors.black // Selected time color
                                    : Colors.black),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (pickedTime != null) {
                        setState(() {
                          selectedEndTime = pickedTime;
                        });
                      }
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.location_on, color: Colors.blue),
                    title: Text(
                      "Location Preference: $selectedLocation",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    subtitle: DropdownMenu<String>(
                      width: MediaQuery.of(context).size.width - 30,
                      initialSelection: selectedLocation,
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      dropdownMenuEntries: const [
                        DropdownMenuEntry(value: "Within City", label: 'Within City'),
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

                  // Rating Filter
                  ListTile(
                    leading: Icon(Icons.star, color: Colors.blue),
                    title: Text(
                      "Minimum Rating: ${selectedRating.toStringAsFixed(1)}",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    subtitle: DropdownMenu<double>(
                      width: MediaQuery.of(context).size.width - 30,
                      initialSelection: selectedRating,
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      dropdownMenuEntries: [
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


                  SizedBox(height: 10),
                  InkWell(
                    onTap: () {
                      if (selectedStartTime != null && selectedEndTime != null) {
                        getFilteredCaregivers(
                          selectedStartTime!,
                          selectedEndTime!,
                          selectedRating,
                          selectedLocation,
                        ).then((caregivers) {
                          onFilterApplied(caregivers, 'search'); // Update parent state
                          Navigator.pop(context);
                        });
                      } else {
                        showTopSnackBar(context, "Please select a valid start and end time.");

                      }


                      //Navigator.pop(context);
                    },
                    child: Container(
                      height: 40,
                      width: 130,
                      decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius:
                          BorderRadius.all(Radius.circular(15))),
                      child: Center(
                        child: Text("Apply Filter",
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
              ),
            );
          },
        );
      },
    );
  }



  Future<List<String>> getTopRatedCaregivers(double minRating) async {
    QuerySnapshot userFeedBackSnapshot = await FirebaseFirestore.instance
        .collection('user_feedback')
        .where('rating', isGreaterThanOrEqualTo: minRating)
        .get();
    //print(userFeedBackSnapshot);
    //print("We are here ...");

    List<String> caregiverIds = userFeedBackSnapshot.docs
        .map((doc) => doc['caregiver_uid'] as String)
        .toList();
    //print(caregiverIds);
    return caregiverIds;
  }


  Future<List<QueryDocumentSnapshot>> getFilteredCaregivers(
      TimeOfDay startTime, TimeOfDay endTime, double minRating, String selectedLocation) async {
    List<String> topRatedCaregivers = await getTopRatedCaregivers(minRating);

    // Debugging output
    //print("Top Rated Caregivers: $topRatedCaregivers");

    if (topRatedCaregivers.isEmpty) {
      //print("No top-rated caregivers found.");
      return [];  // Avoid querying Firestore with an empty whereIn list
    }

    // Convert TimeOfDay to string format "HH:MM"
    String formattedStartTime = "${startTime.hour}:${startTime.minute}";
    String formattedEndTime = "${endTime.hour}:${endTime.minute}";

    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('caregiver-info')
        .where("availabilityData.locationPreferences", isEqualTo: selectedLocation)
        .where(FieldPath.documentId, whereIn: topRatedCaregivers) // Ensure list is non-empty
        .get();

    // Filter caregivers based on working hours
    List<QueryDocumentSnapshot> filteredDocs = snapshot.docs.where((doc) {
      Map<String, dynamic> workingHours = doc['availabilityData']['workingHours'];
      String docStartTime = workingHours['start_time'];  // e.g., "9:0"
      String docEndTime = workingHours['end_time'];  // e.g., "17:0"

      // Convert Firestore time to comparable integer values (minutes since midnight)
      int docStartMinutes = _convertTimeStringToMinutes(docStartTime);
      int docEndMinutes = _convertTimeStringToMinutes(docEndTime);
      int filterStartMinutes = _convertTimeStringToMinutes(formattedStartTime);
      int filterEndMinutes = _convertTimeStringToMinutes(formattedEndTime);

      // Ensure caregiver is available within the requested time range
      //print("Start min: ${docStartMinutes}, filterMin ${filterStartMinutes}");
      //print("Start min: ${docEndMinutes}, filterMin ${filterEndMinutes}");

      return (docStartMinutes <= filterStartMinutes) && (docEndMinutes >= filterEndMinutes);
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
