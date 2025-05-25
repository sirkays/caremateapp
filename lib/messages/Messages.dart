import 'package:flutter/material.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/textFiealds2.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/chat/chat_service.dart';
import 'com_wdiget.dart';

class MessagesScreen extends StatefulWidget {
  final AnimationController animationController;

  const MessagesScreen({Key? key, required this.animationController}) : super(key: key);

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late ScrollController controller;
  late TextEditingController _searchController;
  String _searchQuery = '';
  bool isLoadingSliderDetail = false;
  double sliderImageHeight = 0.0;

  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 0), vsync: this);
    widget.animationController.forward();
    controller = ScrollController(initialScrollOffset: 0.0);
    _searchController = TextEditingController();

    controller.addListener(() {
      if (controller.offset < 0) {
        _animationController.animateTo(0.0);
      } else if (controller.offset > 0.0 && controller.offset < sliderImageHeight) {
        if (controller.offset < (sliderImageHeight / 1.5)) {
          _animationController.animateTo((controller.offset / sliderImageHeight));
        } else {
          _animationController.animateTo((sliderImageHeight / 1.5) / sliderImageHeight);
        }
      }
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });

    loadingSliderDetail();
  }

  @override
  void dispose() {
    _animationController.dispose();
    controller.dispose();
    _searchController.dispose();
    super.dispose();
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
    sliderImageHeight = MediaQuery.of(context).size.width * 1.3;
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
                  left: 10,
                  right: 16,
                  top: MediaQuery.of(context).padding.top + 20,
                  bottom: MediaQuery.of(context).padding.bottom,
                ),
                child: InkWell(
                  onTap: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Messages",
                            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      MyTextFieald2(
                        controller: _searchController,
                        hintText: "Search message, name...",
                        prefixIcon: IconButton(
                          icon: Image.asset(
                            ConstanceData.s12,
                            height: 20,
                          ),
                          onPressed: () {},
                        ),
                        click: () {},
                      ),
                      const SizedBox(height: 30),
                      Expanded(
                        child: _buildUserList(_authService.getCurrentUser()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserList(user) {
    return StreamBuilder(
      stream: _chatService.getUsersStream(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text("Error occurred");
        }
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Text("");
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _noChatsWidget("No Chats Available");
        }

        final filteredUsers = snapshot.data!.where((userData) {
          final fullName = userData['fullName'].toString().toLowerCase();
          final email = userData['email'].toString().toLowerCase();
          return fullName.contains(_searchQuery) || email.contains(_searchQuery);
        }).toList();

        if (filteredUsers.isEmpty) {
          return _noChatsWidget("No Results Found");
        }

        final items = filteredUsers.map<Widget>((userData) {
          return Column(
            children: [
              _buildUserListItem(userData, context),
              const SizedBox(height: 10),
            ],
          );
        }).toList();

        return ListView(
          padding: EdgeInsets.zero,
          children: items,
        );
      },
    );
  }

  Widget _noChatsWidget(String message) {
    return Container(
      width: 300,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 60,
            color: Colors.blue.shade300,
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserListItem(Map<String, dynamic> userData, BuildContext context) {
    if (userData['email'] != _authService.getCurrentUser()!.email) {
      return ComWidget(
        img1: ConstanceData.avatar2,
        username: userData['fullName'],
        email: userData['email'],
        uid: userData['uid'],
      );
    } else {
      return Container();
    }
  }
}
