// ignore_for_file: file_names, override_on_non_overriding_member, unused_import, deprecated_member_use, sized_box_for_whitespace, prefer_const_constructors

import 'package:caremate/Constance/theme.dart';
import 'package:flutter/material.dart';

class MyTextFieald2 extends StatefulWidget {
  final String hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType keyboardtype;
  final bool hideTextfild;
  final TextEditingController? controller;
  final VoidCallback click;

  const MyTextFieald2({
    super.key,
    required this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardtype = TextInputType.text,
    this.hideTextfild = false,
    this.controller,
    required this.click,
  });

  @override
  State<MyTextFieald2> createState() => _MyTextFieald2State();
}

class _MyTextFieald2State extends State<MyTextFieald2> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45,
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
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      // color:
      //     AppTheme.isLightTheme ? HexColor("#FAFAFA") : HexColor("#1F222A"),
      child: TextFormField(
        controller: widget.controller,
        onTap: () {
          widget.click();
        },
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontSize: 12,
            ),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.only(left: 16, top: 16),
          hintText: widget.hintText,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.suffixIcon,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(15),
            //<-- SEE HERE
          ),
        ),
      ),
    );
  }
}
