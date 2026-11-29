import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OperationButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onTap;

  const OperationButton({
    super.key,
    required this.text,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color.lerp(color, Colors.white, .45),
        foregroundColor: LamColors.ink,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        textStyle: LamText.h(16),
      ),
      onPressed: onTap,
      child: Text(text.toLowerCase()),
    );
  }
}
