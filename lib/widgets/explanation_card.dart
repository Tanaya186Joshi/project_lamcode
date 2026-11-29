import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'meadow.dart';

class ExplanationCard extends StatelessWidget {
  final String title;
  final String description;

  const ExplanationCard({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return LamCard(
      margin: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toLowerCase(), style: LamText.h(22)),
          const SizedBox(height: 10),
          Text(description, style: LamText.b(15)),
        ],
      ),
    );
  }
}
