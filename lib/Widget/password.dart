import 'package:flutter/material.dart';

class MyPasswordField extends StatefulWidget {
  final String hintText;
  final Widget? prefixIcon;
  final TextInputType keyboardtype;
  final bool isPasswordField; // Indicates if it's a password field
  final VoidCallback click;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  const MyPasswordField({
    super.key,
    required this.hintText,
    this.prefixIcon,
    this.keyboardtype = TextInputType.text,
    this.isPasswordField = false, // Default to false
    required this.click,
    this.controller,
    this.validator,
  });

  @override
  State<MyPasswordField> createState() => _MyPasswordFieldState();
}

class _MyPasswordFieldState extends State<MyPasswordField> {
  bool _isObscure = true; // Track visibility state for password field
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      child: TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        onTap: widget.click,
        cursorColor: Colors.black,
        obscureText: widget.isPasswordField ? _isObscure : false,
        style: Theme.of(context)
            .textTheme
            .bodyLarge!
            .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.isPasswordField
              ? IconButton(
            icon: Icon(
              _isObscure ? Icons.visibility_off : Icons.visibility,
            ),
            onPressed: () {
              setState(() {
                _isObscure = !_isObscure;
              });
            },
          )
              : null,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: Theme.of(context).primaryColor,
              width: 1.5,
            ),
          ),
        ),
        maxLines: 1,
        scrollController: _scrollController, // Attach ScrollController
        onChanged: (value) {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          }
        },
      ),
    );
  }
}
