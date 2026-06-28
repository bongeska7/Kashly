import 'package:flutter/material.dart';

class StyledFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final int? maxLength;
  final String? Function(String?) validator;

  const StyledFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.maxLength,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(30, 108, 59, 22),
            spreadRadius: 4,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        maxLength: maxLength,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color.fromARGB(30, 108, 59, 22),
          labelText: label,
          labelStyle: const TextStyle(color: Color.fromARGB(255, 108, 59, 22)),
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 108, 59, 22)),
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color.fromARGB(255, 108, 59, 22)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(width: 2, color: Color.fromARGB(255, 108, 59, 22)),
          ),
        ),
        validator: validator,
      ),
    );
  }
}
