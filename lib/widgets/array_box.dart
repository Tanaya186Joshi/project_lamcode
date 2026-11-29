import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ArrayBox extends StatelessWidget {
  final int index;
  final int? value;
  final bool highlighted;

  const ArrayBox({
    super.key,
    required this.index,
    required this.value,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(6),
      child: Column(
        children: [
          // ARRAY BOX
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 60,
            width: 60,
            alignment: Alignment.center,
            transform: Matrix4.translationValues(0, highlighted ? -6 : 0, 0),
            decoration: BoxDecoration(
              color: highlighted
                  ? LamColors.yellow
                  : value == null
                      ? Colors.white
                      : LamColors.cream,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: LamColors.ink, width: 2.8),
              boxShadow: highlighted
                  ? const [BoxShadow(color: Color(0x73FF8A3D), spreadRadius: 5)]
                  : const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 4))],
            ),
            child: Text(
              value == null ? "–" : value.toString(),
              style: LamText.h(24, color: value == null ? const Color(0xFFCFC8BB) : LamColors.ink),
            ),
          ),
          const SizedBox(height: 6),
          // INDEX LABEL
          Text(
            "[$index]",
            style: LamText.code(12, color: LamColors.muted),
          ),
        ],
      ),
    );
  }
}
