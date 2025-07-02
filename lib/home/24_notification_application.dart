// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/More/payment_history.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationApplicationScreen extends StatefulWidget {
  const NotificationApplicationScreen({super.key});

  @override
  State<NotificationApplicationScreen> createState() =>
      _NotificationApplicationScreenState();
}

class _NotificationApplicationScreenState extends State<NotificationApplicationScreen> {
  final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _markNotificationsAsSeen();
  }

  void _markNotificationsAsSeen() async {
    if (currentUserId == null) return;

    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('user_id', isEqualTo: currentUserId)
        .where('seen', isEqualTo: false)
        .get();

    for (var doc in querySnapshot.docs) {
      doc.reference.update({'seen': true});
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
                  "Notifications",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 30),
              ],
            ),
            SizedBox(height: 30),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('notifications')
                    .where('user_id', isEqualTo: currentUserId.toString())
                    .orderBy('created_at', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text("No notifications available."));
                  }

                  var notifications = snapshot.data!.docs;

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      var notificationData =
                      notifications[index].data() as Map<String, dynamic>;

                      String note = notificationData['note'] ?? "No message";
                      String time =
                      _formatTimestamp(notificationData['created_at']);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: com(
                          note,
                          time,
                          notificationData['page'] ?? '', // Use empty string if null
                          notificationData['others'] ?? {}, // Use empty map if null
                        )
                        ,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget com(String note, String time, String page, Map others) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            if (page == 'manage_request' && others['receiverUid'] != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RequestManagerScreen(
                    requestId: others['receiverUid'],
                  ),
                ),
              );
            } else if (page == 'history') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentHistoryScreen(),
                ),
              );
            }
          },
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8), // 80% of screen width
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note,
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12,
                  ),
                  softWrap: true,    // Enable text wrapping
                  overflow: TextOverflow.visible, // Allow text to expand vertically
                  maxLines: 10,      // Maximum lines before truncation
                ),
                SizedBox(height: 5),
                Text(
                  time,
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12,
                    color: Theme.of(context).disabledColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return "Unknown date";
    DateTime dateTime = timestamp.toDate();
    return "${dateTime.day} ${_getMonthName(dateTime.month)}, ${dateTime.year} - ${dateTime.hour}:${dateTime.minute} ${dateTime.hour >= 12 ? 'PM' : 'AM'}";
  }

  String _getMonthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }
}
