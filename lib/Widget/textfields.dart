import 'package:flutter/material.dart';

class MyTextCustomField extends StatefulWidget {
  final VoidCallback click;
  final TextEditingController? controller;
  final TextInputType keyboardtype;
  final String? Function(String?)? validator;
  final String? labelText;
  final double height; // Add height parameter
  final int maxLines;
  final FocusNode? focusNode; // Add this line

  const MyTextCustomField({
    super.key,
    required this.click,
    this.keyboardtype = TextInputType.text,
    this.labelText,
    this.controller,
    this.validator,
    this.height = 60.0, // Default height value
    this.maxLines = 1,
    this.focusNode,
  });

  @override
  State<MyTextCustomField> createState() => _MyTextCustomFieldState();
}

class _MyTextCustomFieldState extends State<MyTextCustomField> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height, // Set the height of the TextField
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        validator: widget.validator,
        keyboardType: widget.keyboardtype,
          maxLines:widget.maxLines,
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
        ), // Ensure single-line input for scrolling effect
        scrollController: _scrollController, // Attach ScrollController
      ),
    );
  }
}
