// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/chat/chat_service.dart';
import 'package:caremate/messages/65_messages_chat_video_call.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MessagesChatScreen extends StatefulWidget {
  final String receiverEmail;
  final String receiverID;

  const MessagesChatScreen({
    super.key,
    required this.receiverEmail,
    required this.receiverID,
  });

  @override
  State<MessagesChatScreen> createState() => _MessagesChatScreenState();
}

class _MessagesChatScreenState extends State<MessagesChatScreen> {
  bool ver = false;
  final TextEditingController _messageController = TextEditingController();

  final ChatService chatService = ChatService();
  final AuthService _authService = AuthService();
  final ScrollController scrollController = ScrollController();

  FocusNode focusNode = FocusNode();


  @override
  void initState() {
    super.initState();
    /*focusNode.addListener(() {
      if (focusNode.hasFocus){
        Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
      }
    });*/
  }

  void scrollDown() {
    scrollController.animateTo(scrollController.position.maxScrollExtent,
        duration: const Duration(seconds: 1), curve: Curves.fastOutSlowIn);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _messageController.dispose();
    focusNode.dispose();
  }

  void sendMessage() async {
    if (_messageController.text.isNotEmpty) {
      await chatService.sendMessage(
          widget.receiverID, _messageController.text.trim());
      Future.delayed(const Duration(milliseconds: 500), () => scrollDown());

    }

    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Padding(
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
                      widget.receiverEmail,
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    Image.asset(
                      AppTheme.isLightTheme
                          ? ConstanceData.a43
                          : ConstanceData.da43,
                      height: 20,
                    )
                  ],
                ),
                SizedBox(
                  height: 30,
                ),
                Text(
                  "",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 12, color: Theme.of(context).disabledColor),
                ),
                SizedBox(
                  height: 30,
                ),
                Expanded(
                  child: _buildUserList(),
                ),
              ],
            ),
          ),
          Container(
            height: ver == true ? 210 : 95,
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
                  topLeft: Radius.circular(15), topRight: Radius.circular(15)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            ver = !ver;
                          });
                        },
                        child: Image.asset(
                          ConstanceData.b15,
                          height: 25,
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      Expanded(
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                            color: AppTheme.isLightTheme
                                ? HexColor("#F0F0F0")
                                : HexColor("#2C2C2E"),
                            borderRadius: BorderRadius.all(Radius.circular(15)),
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
                                    onChanged: (text) {

                                      //Future.delayed(const Duration(milliseconds: 500), () => scrollDown());
                                      //print("Search text: $text");
                                      //print(focusNode.hasFocus);
                                    },
                                    cursorColor: Colors.black,
                                    decoration: InputDecoration(
                                      border: InputBorder.none, // No border
                                      hintText: "Aa", // Placeholder text
                                      hintStyle: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 14,
                                            color:
                                                Theme.of(context).disabledColor,
                                          ),
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 14,
                                          color: Colors
                                              .black, // or any color you prefer
                                        ),
                                  ),
                                ),
                                SizedBox(width: 10), // Optional spacing
                                GestureDetector(
                                  onTap: () => sendMessage(),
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
                  SizedBox(
                    height: 20,
                  ),
                  ver == true
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            GestureDetector(
                              onTap: () {

                                // Add your action here when the column is tapped
                                //print("Column clicked!");
                                // You can perform any action, like opening a file picker or navigating
                              },
                              child: Column(
                                children: [
                                  Image.asset(
                                    ConstanceData.b19,
                                    height: 49,
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    "Attach\nFiles",
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 12,
                                        ),
                                  ),
                                ],
                              ),
                            ),

                            /*InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MessagesChateVideoCallScreen(),
                                  ),
                                );
                              },
                              child: Column(
                                children: [
                                  Image.asset(
                                    ConstanceData.b20,
                                    height: 49,
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ),
                                  Text("Make a\nCall",
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 12,
                                          )),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Image.asset(
                                  ConstanceData.b21,
                                  height: 49,
                                ),
                                SizedBox(
                                  height: 5,
                                ),
                                Text("Request an \nBooking",
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 12,
                                        )),
                              ],
                            ),
                            Column(
                              children: [
                                Image.asset(
                                  ConstanceData.b22,
                                  height: 49,
                                ),
                                SizedBox(
                                  height: 5,
                                ),
                                Text("Make a \nPayment",
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 12,
                                        )),
                              ],
                            ),*/
                          ],
                        )
                      : SizedBox(),
                ],
              ),
            ),

          ),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    String senderID = _authService.getCurrentUser()!.uid;
    return StreamBuilder(
      stream: chatService.getMessages(widget.receiverID, senderID),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text("Error occurred");
        }
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Text("Loading...");
        }

        final items = snapshot.data!.docs.map((doc) {
          return Column(
            children: [
              _buildMessageItem(doc),
              const SizedBox(height: 20), // Add space after each item
            ],
          );
        }).toList();

        return ListView(
          controller: scrollController,
          padding: EdgeInsets.only(bottom: 80),
          children: items,
        );
      },
    );
  }

  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String userId = _authService.getCurrentUser()!.uid;
    bool isCurrentUser = data['senderID'] == userId;
    if (isCurrentUser) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 50,
          ),
          Center(
            child: Text(
              "14:00",
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 12,
                  color: Theme.of(context).disabledColor),
            ),
          ),
          SizedBox(
            width: 25,
          ),
          Expanded(
            child: Container(
              width: 200,
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? Theme.of(context).primaryColor
                    : HexColor("#2C2C2E"),
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  data['message'],
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 14, color: Colors.white),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 10,
          ),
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
          SizedBox(
            width: 10,
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? HexColor("#F0F0F0")
                    : HexColor("#2C2C2E"),
                borderRadius: BorderRadius.only(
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
