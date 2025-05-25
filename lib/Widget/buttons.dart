// ignore_for_file: deprecated_member_use, prefer_const_constructors

import 'package:flutter/material.dart';

class MyButton extends StatefulWidget {
  final String btnName;
  final int backGroundColor;
  final Color color;
  final bool isLoading;
  final VoidCallback click;
  const MyButton({
    super.key,
    required this.btnName,
    required this.click,
    this.isLoading = false,
    this.backGroundColor = 0xFF53C4FE,
    this.color = Colors.white,

  });

  @override
  State<MyButton> createState() => _MyButtonState();
}

class _MyButtonState extends State<MyButton> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.isLoading ? null : widget.click, // Disable tap if loading
      child: Container(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(
          color: widget.isLoading ? Colors.grey : Color(widget.backGroundColor),
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        child: widget.isLoading
            ? Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          ),
        )
            : Center(
          child: Text(
            widget.btnName,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}
