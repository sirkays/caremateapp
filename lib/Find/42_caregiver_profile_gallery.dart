// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:flutter/material.dart';

class CaregiverProfileGallery extends StatefulWidget {
  const CaregiverProfileGallery({super.key});

  @override
  State<CaregiverProfileGallery> createState() =>
      _CaregiverProfileGalleryState();
}

class _CaregiverProfileGalleryState extends State<CaregiverProfileGallery> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Image.asset(
            ConstanceData.a40,
            fit: BoxFit.fill,
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
          )
        ],
      ),
    );
  }
}
