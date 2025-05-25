import 'package:flutter/material.dart';

class PasswordCustomField extends StatefulWidget {
  final VoidCallback click;
  final TextEditingController? controller;
  final TextInputType keyboardtype;
  final String? Function(String?)? validator;
  final String? labelText;
  final double height;
  final bool isPassword; // Add isPassword parameter

  const PasswordCustomField({
    super.key,
    required this.click,
    this.keyboardtype = TextInputType.text,
    this.labelText,
    this.controller,
    this.validator,
    this.height = 60.0,
    this.isPassword = false, // Default isPassword to false
  });

  @override
  State<PasswordCustomField> createState() => _PasswordCustomFieldState();
}

class _PasswordCustomFieldState extends State<PasswordCustomField> {
  bool _obscureText = true; // State to toggle password visibility

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        keyboardType: widget.keyboardtype,
        obscureText: widget.isPassword ? _obscureText : false, // Handle password visibility
        onTap: () {
          widget.click();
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
          suffixIcon: widget.isPassword
              ? IconButton(
            icon: Icon(
              _obscureText ? Icons.visibility_off : Icons.visibility,
              color: Colors.black,
            ),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          )
              : null,
        ),
        maxLines: widget.isPassword ? 1 : 3, // Restrict to 1 line for passwords
      ),
    );
  }
}
