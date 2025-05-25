// ignore_for_file: file_names

import 'package:caremate/Constance/constance.dart';
import 'package:flutter/material.dart';

class MessagesChateVideoCallScreen extends StatefulWidget {
  const MessagesChateVideoCallScreen({super.key});

  @override
  State<MessagesChateVideoCallScreen> createState() =>
      _MessagesChateVideoCallScreenState();
}

class _MessagesChateVideoCallScreenState
    extends State<MessagesChateVideoCallScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Image.asset(
              ConstanceData.b23,
              fit: BoxFit.fill,
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
            ),
          )
        ],
      ),
    );
  }
}
