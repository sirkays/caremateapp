import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Add this import

class MyPhoneCustomField extends StatefulWidget {
  final VoidCallback click;
  final TextEditingController? controller;
  final TextInputType keyboardtype;
  final String? Function(String?)? validator;
  final String? labelText;
  final double height;
  final int maxLines;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters; // Add this

  const MyPhoneCustomField({
    super.key,
    required this.click,
    this.keyboardtype = TextInputType.text,
    this.labelText,
    this.controller,
    this.validator,
    this.height = 60.0,
    this.maxLines = 1,
    this.focusNode,
    this.inputFormatters, // Add this
  });

  @override
  State<MyPhoneCustomField> createState() => _MyPhoneCustomFieldState();
}

class _MyPhoneCustomFieldState extends State<MyPhoneCustomField> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        validator: widget.validator,
        keyboardType: widget.keyboardtype,
        maxLines: widget.maxLines,
        inputFormatters: widget.inputFormatters, // Add this
        onTap: () {
          widget.click();
        },
        onChanged: (value) {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          }
        },
        cursorColor: Colors.black,
        style: Theme.of(context)
            .textTheme
            .bodyLarge!
            .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          labelText: widget.labelText,
          border: const OutlineInputBorder(),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black),
          ),
          labelStyle: const TextStyle(color: Colors.black),
        ),
        scrollController: _scrollController,
      ),
    );
  }
}