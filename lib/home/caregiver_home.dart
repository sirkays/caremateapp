// ignore_for_file: prefer_const_constructors, annotate_overrides, unnecessary_new, prefer_const_literals_to_create_immutables

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/37_caregiver_profile.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/Find/Find.dart';
import 'package:caremate/More/87_more_my_profile.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/caregiver_info/personal_info.dart';
import 'package:caremate/chat/chat_service.dart';
import 'package:caremate/home/15_home_next_Interview_notification.dart';
import 'package:caremate/home/17_my%20_favorites.dart';
import 'package:caremate/home/24_notification_application.dart';
import 'package:caremate/messages/chat_page.dart';
import 'package:caremate/messages/com_wdiget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class CareGiverHome extends StatefulWidget {
  final AnimationController animationController;

  const CareGiverHome({super.key, required this.animationController});

  @override
  State<CareGiverHome> createState() => _CareGiverHomeState();
}

class _CareGiverHomeState extends State<CareGiverHome> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late ScrollController controller;
  bool isLoadingSliderDetail = false;
  var sliderImageHieght = 0.0;
  final AuthService _authService = AuthService();
  final ChatService _chatService = ChatService();

  bool _isCaregiver = false;
  String _username = "";
  String? selectedRequestId;
  String selectedFullName = "";
  String? _selectedLastMessage;
  String? _selectedFormattedDate;
  String _selectedEmail = "";
  String _selectedUid = "";
  String? selectedFromTime;
  String? selectedToTime;
  bool _initialSelectionDone = false;
  String? _profileImageUrl;
  bool _profileComplete = true;
  bool _loading = true;
  bool isEmptyCares = false;
  late Future<List<Widget>> _activeRequestsFuture;

  Future<void> _getUserFullName() async {
    User? user = FirebaseAuth.instance.currentUser;
    String? currentUserId = user?.uid;
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(currentUserId)
        .get();

    var snapshot = doc.data() as Map<String, dynamic>;
    _username = snapshot['fullName'];
  }

  Future<void> _fetchCaregiverInfo() async {
    User? user = FirebaseAuth.instance.currentUser;
    String? currentUserId = user?.uid;
    final doc = await FirebaseFirestore.instance
        .collection('caregiver-info')
        .doc(currentUserId)
        .get();
    if (mounted) {
      setState(() {
        _profileComplete = doc.data()?['completed'] == true;
        _loading = false;
      });
    }
  }

  Future<void> _checkCaregiverStatus() async {
    User? user = FirebaseAuth.instance.currentUser;
    String? currentUserId = user?.uid;

    if (currentUserId != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(currentUserId)
          .get();
      DocumentSnapshot user_doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUserId)
          .get();
      var snapshot = user_doc.data() as Map<String, dynamic>;

      _isCaregiver = true;
    }
  }

  Future<void> _loadProfileImage() async {
    final url = await _authService.loadProfileImage();
    setState(() {
      _profileImageUrl = url;
    });
  }

  void initState() {
    _checkCaregiverStatus();
    _fetchCaregiverInfo();
    _getUserFullName();
    _loadProfileImage();
    _activeRequestsFuture = _getActiveRequests();
    _animationController =
        AnimationController(duration: Duration(milliseconds: 0), vsync: this);
    widget.animationController.forward();
    controller = ScrollController(initialScrollOffset: 0.0);

    controller.addListener(() {
      if (context != null) {
        if (controller.offset < 0) {
          _animationController.animateTo(0.0);
        } else if (controller.offset > 0.0 && controller.offset < sliderImageHieght) {
          if (controller.offset < ((sliderImageHieght / 1.5))) {
            _animationController.animateTo((controller.offset / sliderImageHieght));
          } else {
            _animationController.animateTo((sliderImageHieght / 1.5) / sliderImageHieght);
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

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    sliderImageHieght = MediaQuery.of(context).size.width * 1.3;
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (BuildContext context, Widget? child) {
        return FadeTransition(
          opacity: widget.animationController,
          child: Transform(
            transform: Matrix4.translationValues(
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
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ClipOval(
                          child: _profileImageUrl != null
                              ? CachedNetworkImage(
                            imageUrl: _profileImageUrl!,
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
                            errorWidget: (context, url, error) => Icon(Icons.error),
                          )
                              : Image.asset(
                            ConstanceData.b26,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Good Day!",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(fontSize: 12),
                            ),
                            SizedBox(height: 5),
                            Text(
                              _username,
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Spacer(),
                        Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => NotificationApplicationScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 40,
                                  width: 40,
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
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        ConstanceData.h7,
                                        height: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('notifications')
                                  .where('user_id', isEqualTo: user?.uid)
                                  .where('seen', isEqualTo: false)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const SizedBox();
                                }
                                int unseenCount = snapshot.data!.docs.length;
                                return unseenCount > 0
                                    ? CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Color(0xFFFA4169),
                                  child: Text(
                                    unseenCount.toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                                    : const SizedBox();
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                    SizedBox(height: 30),
                    Row(
                      children: [
                        Text(
                          "Current Resident",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        Spacer(),
                      ],
                    ),
                    SizedBox(height: 30),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          if (!_profileComplete)
                            SizedBox(
                              height: 150,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Image.asset(
                                        ConstanceData.h8,
                                        height: 150,
                                      ),
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "You need to update your caregiver profile",
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(
                                              fontSize: 12,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 20),
                                          InkWell(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => UserDetailsPage(),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              height: 40,
                                              width: 180,
                                              decoration: BoxDecoration(
                                                color: HexColor("#FE9870"),
                                                borderRadius:
                                                BorderRadius.all(Radius.circular(15)),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  "Update Care Giver Profile",
                                                  textAlign: TextAlign.center,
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
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 20),
                                ],
                              ),
                            ),
                          if (!_profileComplete) SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              if (_selectedUid != "") {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return Theme(
                                      data: Theme.of(context).copyWith(
                                        dialogBackgroundColor: AppTheme.isLightTheme
                                            ? Colors.white
                                            : HexColor("#3A3A3C"),
                                      ),
                                      child: AlertDialog(
                                        title: Column(
                                          children: [
                                            Stack(
                                              alignment: Alignment.bottomRight,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.all(2.0),
                                                  child: Image.asset(
                                                    ConstanceData.h10,
                                                    height: 80,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 30),
                                            Column(
                                              children: [
                                                Text(
                                                  _selectedLastMessage ?? "No message",
                                                  textAlign: TextAlign.center,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displayLarge!
                                                      .copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                SizedBox(height: 10),
                                                Divider(),
                                                SizedBox(height: 5),
                                                InkWell(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) => MessagesChatScreenAlt(
                                                          fullName: selectedFullName,
                                                          receiverEmail: _selectedEmail,
                                                          receiverID: _selectedUid,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: Text(
                                                    "Send a message",
                                                    textAlign: TextAlign.center,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayLarge!
                                                        .copyWith(
                                                      fontSize: 12,
                                                      color: Theme.of(context)
                                                          .disabledColor,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(height: 5),
                                                Divider(),
                                                SizedBox(height: 10),
                                                InkWell(
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: Text(
                                                    "Close",
                                                    textAlign: TextAlign.center,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayLarge!
                                                        .copyWith(
                                                      fontSize: 12,
                                                      color:
                                                      Theme.of(context).primaryColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(2.0),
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
                                  borderRadius: BorderRadius.all(Radius.circular(15)),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Resident",
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(
                                              fontSize: 14,
                                              color: HexColor("#FE9870"),
                                            ),
                                          ),
                                          SizedBox(height: 5),
                                          Text(
                                            selectedFullName ?? "",
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(fontSize: 12),
                                          ),
                                          SizedBox(height: 5),
                                          Text(
                                            selectedFromTime != null && selectedToTime != null
                                                ? "Today $selectedFromTime - $selectedToTime"
                                                : "Select cares",
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(fontSize: 14),
                                          )
                                        ],
                                      ),
                                      Spacer(),
                                      Stack(
                                        alignment: Alignment.bottomRight,
                                        children: [
                                          if (isEmptyCares)
                                            Padding(
                                              padding: const EdgeInsets.all(2.0),
                                              child: Image.asset(
                                                ConstanceData.h21,
                                              ),
                                            ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 30),
                          Row(
                            children: [
                              Text(
                                "Cares",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                              Spacer(),
                            ],
                          ),
                          SizedBox(height: 20),
                          FutureBuilder<List<Widget>>(
                            future: _activeRequestsFuture,  // Use the pre-initialized future
                            builder: (context, snapshot) {
                              double containerHeight = 150;
                              Widget content;

                              if (snapshot.connectionState == ConnectionState.waiting) {
                                content = const Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                  ),
                                );
                              } else if (snapshot.hasError || !snapshot.hasData) {
                                content = const Center(child: Text("Error loading requests"));
                              } else if (snapshot.data!.isEmpty) {
                                containerHeight = 50;
                                content = const Center(child: Text("No cares available"));
                                isEmptyCares = true;
                              } else {
                                if (!_initialSelectionDone) {
                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    setState(() {
                                      _initialSelectionDone = true;
                                    });
                                  });
                                }
                                content = Row(children: snapshot.data!);
                                content = ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [content],
                                );
                              }

                              return SizedBox(height: containerHeight, child: content);
                            },
                          ),
                          SizedBox(height: 30),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<List<Widget>> _getActiveRequests() async {
    final currentUserUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserUid == null) return [];

    final requests = await FirebaseFirestore.instance
        .collection('requests')
        .where('receiverUid', isEqualTo: currentUserUid)
        .where('status', isEqualTo: 'active')
        .get();

    List<Widget> requestWidgets = [];

    for (var request in requests.docs) {
      final data = request.data();
      final senderUid = data['senderUid'];
      final fromTime = data['fromTime'];
      final toTime = data['toTime'];
      final requestId = request.id;

      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(senderUid)
          .get();

      final fullName = userDoc.data()?['fullName'] ?? 'Unknown';
      final email = userDoc.data()?['email'] ?? 'Unknown';

      final messageData = await _chatService.getLastMessage(senderUid);
      final messageFormattedData = ChatService.formatMessage(messageData);

      requestWidgets.add(
        _buildComWidget(
          requestId,
          fullName,
          fromTime,
          toTime,
          senderUid,
          email,
          messageFormattedData['lastMessage'],
          messageFormattedData['formattedDate'],
        ),
      );
      requestWidgets.add(const SizedBox(width: 10));

      if (requestWidgets.length == 1 && !_initialSelectionDone) {}
    }

    if (requestWidgets.isNotEmpty) {
      requestWidgets.removeLast();
    }

    return requestWidgets;
  }

  Widget _buildComWidget(
      String requestId,
      String fullName,
      String fromTime,
      String toTime,
      String senderUid,
      String email,
      String lastMessage,
      String formattedDate,
      ) {
    return GestureDetector(
      key: ValueKey(requestId),
      onTap: () {
        setState(() {
          if (lastMessage.length > 15) {
            lastMessage = "${lastMessage.substring(0, 15)}...";
          }
          selectedRequestId = requestId;
          selectedFullName = fullName;
          _selectedEmail = email;
          _selectedUid = senderUid;
          _selectedLastMessage = "Last Message: $lastMessage ";
          _selectedFormattedDate = formattedDate;
          selectedFromTime = fromTime;
          selectedToTime = toTime;
        });
      },
      child: com(
        fullName,
        senderUid,
        isSelected: selectedRequestId == requestId,
      ),
    );
  }

  Widget com(String tex, String senderUid, {bool isSelected = false}) {
    const double badgeHeight = 20;
    return SingleChildScrollView(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              StreamBuilder<DatabaseEvent>(
                stream: FirebaseDatabase.instance.ref("users/$senderUid/status").onValue,
                builder: (context, statusSnap) {
                  final isOnline =
                      statusSnap.hasData && statusSnap.data?.snapshot.value == "online";

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('Users')
                        .doc(senderUid)
                        .get(),
                    builder: (context, userSnap) {
                      if (userSnap.hasData && userSnap.data!.exists) {
                        final data = userSnap.data!.data() as Map<String, dynamic>;
                        final url = data['profileImageUrl'] as String?;
                        if (url != null && url.isNotEmpty) {
                          return ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: url,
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
                              errorWidget: (context, url, error) => Icon(Icons.error),
                            ),
                          );
                        } else {
                          return ClipOval(
                            child: Image.asset(
                              ConstanceData.h10,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                            ),
                          );
                        }
                      } else {
                        return ClipOval(
                          child: Image.asset(
                            ConstanceData.h10,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        );
                      }
                    },
                  );
                },
              ),
              StreamBuilder<DatabaseEvent>(
                stream: FirebaseDatabase.instance.ref("users/$senderUid/status").onValue,
                builder: (context, statusSnap) {
                  final isOnline =
                      statusSnap.hasData && statusSnap.data?.snapshot.value == "online";

                  return isOnline
                      ? Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        ConstanceData.h18,
                        height: 18,
                      ),
                    ),
                  )
                      : SizedBox();
                },
              ),
            ],
          ),
          SizedBox(height: 5),
          Column(
            children: [
              Text(
                tex,
                style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12),
              ),
              isSelected
                  ? Container(
                margin: EdgeInsets.only(top: 1),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "current",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
                  : SizedBox(height: badgeHeight)
            ],
          ),
        ],
      ),
    );
  }
}