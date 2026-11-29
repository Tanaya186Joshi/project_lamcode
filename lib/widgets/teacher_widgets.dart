import 'dart:math';

import 'package:flutter/material.dart';

import '../services/teacher_service.dart';
import '../theme/app_theme.dart';
import 'meadow.dart';

/// Small building blocks shared by the teacher dashboard screens.

class KpiTile extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;
  final IconData icon;
  const KpiTile({super.key, required this.value, required this.label, required this.accent, required this.icon});

  @override
  Widget build(BuildContext context) {
    return LamCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LamColors.ink, width: 2),
          ),
          child: Icon(icon, size: 20, color: LamColors.ink),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: LamText.h(22))),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: LamText.small()),
          ]),
        ),
      ]),
    );
  }
}

/// Lays tiles out two (or three, on wide screens) per row.
class TileGrid extends StatelessWidget {
  final List<Widget> children;
  const TileGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth > 640 ? 3 : 2;
      const gap = 10.0;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final t in children) SizedBox(width: w, child: t)],
      );
    });
  }
}

class SectionCard extends StatelessWidget {
  final String title;
  final String? trailing;
  final Widget child;
  const SectionCard({super.key, required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return LamCard(
      margin: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(title, style: LamText.h(20))),
          if (trailing != null) Text(trailing!, style: LamText.small()),
        ]),
        const SizedBox(height: 12),
        child,
      ]),
    );
  }
}

/// Coloured tag for a student status or a topic verdict / class action.
class InsightTag extends StatelessWidget {
  final String label;
  const InsightTag(this.label, {super.key});

  static Color colorFor(String label) {
    switch (label) {
      case 'needs help':
      case 'weak':
      case 'repeat in class':
        return LamColors.coral;
      case 'okay':
      case 'quick revision':
        return LamColors.yellow;
      case 'strong':
      case 'excelling':
      case 'class is strong':
        return LamColors.green;
      case 'on track':
        return LamColors.blue;
      case 'inactive':
        return LamColors.locked;
      default:
        return const Color(0xFFF1ECDF);
    }
  }

  @override
  Widget build(BuildContext context) => LamTag(label, color: colorFor(label));
}

/// Simple vertical bars (e.g. app time per day).
class MiniBars extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final String Function(double) format;
  final int highlight;
  const MiniBars({
    super.key,
    required this.values,
    required this.labels,
    required this.format,
    this.highlight = -1,
  });

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<double>(1, (a, b) => max(a, b));
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Tooltip(
                message: '${labels[i]}: ${format(values[i])}',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    if (values[i] > 0 && values.length <= 7)
                      FittedBox(child: Text(format(values[i]), style: LamText.h(11))),
                    const SizedBox(height: 3),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: values[i] / maxV),
                      duration: Duration(milliseconds: 400 + i * 40),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, _) => Container(
                        height: 4 + t * 104,
                        decoration: BoxDecoration(
                          color: values[i] == 0
                              ? LamColors.locked
                              : (i == highlight ? LamColors.yellow : const Color(0xFFBFE3F7)),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
                          border: Border.all(color: LamColors.ink, width: 1.8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(child: Text(labels[i], style: LamText.h(11, color: LamColors.muted))),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One row: name · accuracy bar · % · tag
class AccuracyRow extends StatelessWidget {
  final String name;
  final num? accuracy;
  final int answers;
  final Color color;
  final String? tag;
  final String? note;
  const AccuracyRow({
    super.key,
    required this.name,
    required this.accuracy,
    required this.answers,
    required this.color,
    this.tag,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final started = answers > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name.toLowerCase(), style: LamText.h(16, color: started ? LamColors.ink : LamColors.lockedText))),
          if (tag != null) InsightTag(tag!),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: LamProgressBar(value: (accuracy ?? 0) / 100, height: 12, color: color)),
          const SizedBox(width: 10),
          SizedBox(
            width: 92,
            child: Text(
              started ? '${accuracy ?? 0}% · $answers ans' : 'no answers',
              textAlign: TextAlign.right,
              style: LamText.b(12, weight: FontWeight.w800, color: started ? LamColors.ink : LamColors.lockedText),
            ),
          ),
        ]),
        if (note != null && note!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(note!, style: LamText.small()),
        ],
      ]),
    );
  }
}

/// A bullet list of insight sentences, said by Mr. Lam.
class InsightList extends StatelessWidget {
  final List<String> items;
  const InsightList(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final s in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.lightbulb_rounded, size: 18, color: LamColors.yellowDeep),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(s, style: LamText.b(14.5, weight: FontWeight.w700))),
            ]),
          ),
      ],
    );
  }
}

/// Converts the API's daily rows into 14 bars ending today.
({List<double> values, List<String> labels}) lastDays(List<dynamic> daily, {int days = 14, String key = 'seconds'}) {
  final byDay = {for (final d in daily) d['day'] as String: ((d[key] ?? 0) as num).toDouble()};
  final values = <double>[];
  final labels = <String>[];
  final now = DateTime.now().toUtc();
  for (var i = days - 1; i >= 0; i--) {
    final d = now.subtract(Duration(days: i));
    final k = d.toIso8601String().substring(0, 10);
    values.add(byDay[k] ?? 0);
    labels.add(days <= 7 ? 'MTWTFSS'[d.weekday - 1].toLowerCase() : '${d.day}');
  }
  return (values: values, labels: labels);
}

String fmtMinutes(double seconds) => formatDuration(seconds);
