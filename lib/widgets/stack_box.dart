import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StackBox extends StatelessWidget {
  final int index;
  final int? value;
  final bool? highlighted;

  const StackBox({
    super.key,
    required this.index,
    required this.value,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 55,
      decoration: BoxDecoration(
        color: highlighted == true
            ? LamColors.yellow
            : value == null
                ? Colors.white
                : LamColors.coral,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: LamColors.ink,
          width: 2.8,
        ),
      ),
      child: Center(
        child: Text(
          value == null ? "empty" : value.toString(),
          style: LamText.h(20, color: value == null ? const Color(0xFFCFC8BB) : LamColors.ink),
        ),
      ),
    );
  }
}
