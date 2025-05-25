import 'package:caremate/Find/create_request.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/chat/chat_service.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';

import 'com_wdiget.dart';

class MessagesChatScreenAlt extends StatefulWidget {
  final String fullName;
  final String receiverEmail;
  final String receiverID;

  const MessagesChatScreenAlt({
    Key? key,
    required this.fullName,
    required this.receiverEmail,
    required this.receiverID,
  }) : super(key: key);

  @override
  State<MessagesChatScreenAlt> createState() => _MessagesChatScreenAltState();
}

class _MessagesChatScreenAltState extends State<MessagesChatScreenAlt> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  final ChatService chatService = ChatService();
  final AuthService _authService = AuthService();
  FocusNode focusNode = FocusNode();
  bool ver = false;

  @override
  void initState() {
    super.initState();
    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
      }
    });
    Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
  }
  void _showRequestModal(BuildContext context, String requestId, String caregiverId) async {
    String buttonText = "Create Request";
    if(requestId == ""){

    }else{
      DocumentSnapshot requestDoc = await FirebaseFirestore.instance
          .collection('requests')
          .doc(requestId)
          .get();
      buttonText = requestDoc.exists ? "Manage Request" : "Create Request";
    }




    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
                onPressed: () async {
                  // Show loading modal
                  showDialog(
                    context: context,
                    barrierDismissible: false, // Prevent user from dismissing the modal
                    builder: (context) {
                      return Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(20),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                              ),
                              SizedBox(width: 16),
                              Text("Please wait...", style: TextStyle(fontSize: 16)),
                            ],
                          ),
                        ),
                      );
                    },
                  );

                  // Simulate some delay (e.g., API call)
                  await Future.delayed(const Duration(seconds: 2));

                  // Close loading modal
                  Navigator.pop(context);

                  // Navigate to the appropriate screen
                  if (buttonText == "Manage Request") {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RequestManagerScreen(requestId: requestId),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RequestinterviewStep1PlanScreen(receiverUid: caregiverId),
                      ),
                    );
                  }
                },
                child: Text(buttonText, style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        );

      },
    );
  }
  void scrollDown() {
    // Ensure the controller is attached before scrolling
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(seconds: 1),
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    scrollController.dispose(); // Dispose the ScrollController
    focusNode.dispose();
    super.dispose();
  }

  void sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      await chatService.sendMessage(
        widget.receiverID,
        _messageController.text.trim(),
      );
      _messageController.clear();
      scrollDown();
    }
  }

  Future<String?> getRequestId(String requestUid, String senderUid) async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('requests')
        .where('receiverUid', isEqualTo: requestUid)
        .where('senderUid', isEqualTo: senderUid)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return querySnapshot.docs.first.id; // Return the first matching document ID
    } else {
      return null; // Return null if no matching document is found
    }
  }

  @override
  Widget build(BuildContext context) {
    String senderID = _authService.getCurrentUser()!.uid;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Image.asset(
              AppTheme.isLightTheme ? ConstanceData.h31 : ConstanceData.dh31,
              height: 25,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          widget.fullName,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () async {
                String? requestId = await getRequestId(widget.receiverID, senderID);
                DocumentSnapshot caregiverInfo = await FirebaseFirestore.instance
                    .collection('caregiver-info')
                    .doc(widget.receiverID)
                    .get();

                if(!caregiverInfo.exists){
                  DocumentSnapshot caregiverInfo = await FirebaseFirestore.instance
                      .collection('caregiver-info')
                      .doc(senderID)
                      .get();
                }

                if (requestId != null) {
                  _showRequestModal(context, requestId, caregiverInfo.id);
                } else {
                  _showRequestModal(context, "", caregiverInfo.id);
                  // Optionally, you can handle the case where no request exists
                }
              },
              child: const Text("Manage")/*Image.asset(
                AppTheme.isLightTheme ? ConstanceData.a43 : ConstanceData.da43,
                height: 20,
              ),*/
            ),
          ),

        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(right: 12, left: 12),
        child:Column(
          children: [
            Expanded(child: _buildMessageList(senderID)),
            _buildMessageInput(),
          ],
        )
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      height: ver ? 210 : 95,
      width: double.infinity,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppTheme.isLightTheme
                ? const Color.fromARGB(255, 231, 231, 231)
                : Colors.transparent,
            blurRadius: 6.0,
            spreadRadius: 2.0,
            offset: const Offset(0.0, 0.0),
          ),
        ],
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            const SizedBox(width: 20),
            Expanded(
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: AppTheme.isLightTheme
                      ? HexColor("#F0F0F0")
                      : HexColor("#2C2C2E"),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          focusNode: focusNode,
                          cursorColor: Colors.black,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Aa",
                            hintStyle: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                              fontSize: 14,
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                          style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: sendMessage,
                        child: Image.asset(
                          ConstanceData.b18,
                          height: 25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList(senderID) {
    return StreamBuilder<QuerySnapshot>(
      stream: chatService.getMessages(widget.receiverID, senderID),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("Error occurred"));
        }
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          ));
        }

        final items = snapshot.data!.docs.map((doc) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

          String timestamp = ComWidget.getTimeStamp(data['timestamp']);

          return Column(
            children: [
              Center(
                child: Text(
                  timestamp,
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(
                      fontSize: 12,
                      color: Theme.of(context).disabledColor),
                ),
              ),
              const SizedBox(height: 10),
              _buildMessageItem(data),
              const SizedBox(height: 20),
            ],
          );
        }).toList();

        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.only(bottom: 30),
          children: items,
        );
      },
    );
  }

  Widget _buildMessageItem(Map data) {
    String userId = _authService.getCurrentUser()!.uid;
    bool isCurrentUser = data['senderID'] == userId;

    if (isCurrentUser) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(width: 50),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? Theme.of(context).primaryColor
                    : HexColor("#2C2C2E"),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  data['message'],
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('Users')
                .doc(userId) // Make sure `userId` is available in scope
                .get(),
            builder: (context, snapshot) {
              String? imageUrl;
              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                imageUrl = data['profileImageUrl'] as String?;
              }

              return CircleAvatar(
                radius: 15, // height of 30
                backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                    ? NetworkImage(imageUrl)
                    : AssetImage(ConstanceData.avatar) as ImageProvider,
              );
            },
          ),
        ],
      );
    } else {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('Users')
                .doc(userId) // Make sure `userId` is available in scope
                .get(),
            builder: (context, snapshot) {
              String? imageUrl;
              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                imageUrl = data['profileImageUrl'] as String?;
              }

              return CircleAvatar(
                radius: 15, // height of 30
                backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                    ? NetworkImage(imageUrl)
                    : AssetImage(ConstanceData.avatar) as ImageProvider,
              );
            },
          ),FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('Users')
                .doc(data['senderID']) // Make sure `userId` is available in scope
                .get(),
            builder: (context, snapshot) {
              String? imageUrl;
              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                imageUrl = data['profileImageUrl'] as String?;
              }

              return CircleAvatar(
                radius: 15, // height of 30
                backgroundImage: (imageUrl != null && imageUrl.isNotEmpty)
                    ? NetworkImage(imageUrl)
                    : AssetImage(ConstanceData.avatar) as ImageProvider,
              );
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? HexColor("#F0F0F0")
                    : HexColor("#2C2C2E"),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  data['message'],
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
  }
}
