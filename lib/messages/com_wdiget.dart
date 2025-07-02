import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/chat/chat_service.dart';
import 'package:caremate/messages/chat_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class ComWidget extends StatelessWidget {
  final String img1;
  final String username;
  final String email;
  final String uid;
  final ChatService _chatService = ChatService();

  static final Map<String, String> _profileImageCache = {};

  ComWidget({
    super.key,
    required this.img1,
    required this.username,
    required this.email,
    required this.uid,
  });

  static String getTimeStamp(timeStamp) {
    Timestamp? timestamp = timeStamp;
    String formattedDate = "";
    if (timestamp != null) {
      DateTime dateTime = timestamp.toDate();
      DateTime now = DateTime.now();
      int differenceInDays = DateTime(now.year, now.month, now.day)
          .difference(DateTime(dateTime.year, dateTime.month, dateTime.day))
          .inDays;

      if (differenceInDays == 0) {
        formattedDate = DateFormat('hh:mm a').format(dateTime);
      } else if (differenceInDays == 1) {
        formattedDate = "Yesterday";
      } else {
        formattedDate = DateFormat('MM/dd/yy').format(dateTime);
      }
    }
    return  formattedDate;
  }


  Future<Map<String, dynamic>?> _fetchLastMessage() async {
    final messageData = await _chatService.getLastMessage(uid);
    return ChatService.formatMessage(messageData);
  }

  // Helper function to get profile image with caching
  Future<String?> _getProfileImageUrl() async {
    // Return cached value if available
    if (_profileImageCache.containsKey(uid)) {
      return _profileImageCache[uid];
    }

    // Fetch from Firestore if not in cache
    try {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(uid)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final url = data['profileImageUrl'] as String?;
        if (url != null && url.isNotEmpty) {
          _profileImageCache[uid] = url;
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
    return FutureBuilder<Map<String, dynamic>?> (
      future: _fetchLastMessage(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(); // Placeholder during loading
        }
        if (snapshot.hasError) {
          return const Text("Error loading message");
        }
        final data = snapshot.data;
        final lastMessage = data?['lastMessage'] ?? "New User";
        final formattedDate = data?['formattedDate'] ?? "";

        if (lastMessage == "New User" || lastMessage.isEmpty) {
          return Container(
            width: 300,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.lightBlue.shade100, // Light blue background
              borderRadius: BorderRadius.circular(16), // Rounded edges
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.blue, // Blue pill background
                  borderRadius: BorderRadius.circular(30), // Rounded pill shape
                ),
                child: const Text(
                  'You have no chat',
                  style: TextStyle(
                    color: Colors.white, // White text
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }

        return FutureBuilder<String?>(
          future: _getProfileImageUrl(),
          builder: (context, imageSnapshot) {
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MessagesChatScreenAlt(
                      fullName: username,
                      receiverEmail: email,
                      receiverID: uid,
                    ),
                  ),
                );
              },
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: _buildProfileImage(imageSnapshot),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            username,
                            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            lastMessage,
                            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                              fontSize: 12,
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      formattedDate,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                        color: Theme.of(context).disabledColor,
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
  Widget _buildProfileImage(AsyncSnapshot<String?> snapshot) {
    final imageUrl = snapshot.data;
    final isLoading = snapshot.connectionState == ConnectionState.waiting;

    return ClipOval(
      child: SizedBox(
        width: 30,
        height: 30,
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
            img1,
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
          img1,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
