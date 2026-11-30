import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_forward_rounded, size: 20),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: JepretYukColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: JepretYukColors.border,
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
