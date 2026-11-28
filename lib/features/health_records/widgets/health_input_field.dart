import 'package:flutter/material.dart';

/// Reusable numeric text form field for health metrics.
class HealthInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final IconData icon;
  final Color iconColor;
  final String? Function(String?) validator;

  const HealthInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.unit,
    required this.icon,
    required this.iconColor,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        prefixIcon: Icon(icon, color: iconColor),
      ),
      validator: validator,
    );
  }
}
