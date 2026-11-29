import 'dart:convert';
import '../widgets/mr_lam.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/api_config.dart';
import '../services/auth_service.dart';
import '../services/tracking_service.dart';
import '../theme/app_theme.dart';
import '../widgets/meadow.dart';

class LabScreen extends StatefulWidget {
  const LabScreen({super.key});

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  bool _labGreeted = false; // Mr. Lam greets once per visit
  final List<String> experiments = [
    "Insert / Delete an element from Array",
    "Read & Display Array Elements",
    "Search an element in Array",
    "Merge Two Arrays",
    "Implement Stack using Arrays",
    "Evaluate Postfix Expression",
    "Convert Infix to Postfix",
    "Implement Queue using Arrays",
    "Stack using Two Queues",
    "Double Ended Queue (Deque)",
    "Singly Linked List",
    "Doubly Linked List",
    "Hashing – Linear Probing",
    "Hashing – Quadratic Probing",
    "Graph Traversal – BFS",
    "Graph Traversal – DFS",
  ];

  String? selectedExperiment;
  bool isRunning = false;

  final TextEditingController codeController = TextEditingController(
    text: '''#include <stdio.h>

int main() {

    // Write your code here

    return 0;
}''',
  );

  @override
  void initState() {
    super.initState();
    TrackingService.watchTyping(codeController); // typing shows on the teacher dashboard
  }

  String output = "Press RUN to execute your program...";

  final Map<String, List<String>> hints = {
    "Insert / Delete an element from Array": [
      "Think about array indexes.",
      "Shift elements before inserting or deleting.",
      "Update the logical size after every operation.",
    ],
    "Graph Traversal – BFS": [
      "Use a Queue.",
      "Maintain a visited array.",
      "Visit neighbours level by level.",
    ],
  };

  Future<void> runCode() async {
    setState(() {
      isRunning = true;
      output = "Running...";
    });

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/run"),
        // logged-in token lets the teacher dashboard count this lab run
        headers: AuthService.authHeaders(),
        body: jsonEncode({
          "code": codeController.text,
          "input": "",
          "title": selectedExperiment,
        }),
      );

      final data = jsonDecode(response.body);

      setState(() {
        output = data["stdout"] ??
            data["compileError"] ??
            data["runtimeError"] ??
            "Done";
        isRunning = false;
      });
    } catch (e) {
      setState(() {
        output = e.toString();
        isRunning = false;
      });
    }
  }

  // UI-only: which topic tag to show next to each experiment
  static const _tags = [
    ('arrays', LamColors.orange),
    ('arrays', LamColors.orange),
    ('arrays', LamColors.orange),
    ('arrays', LamColors.orange),
    ('stacks', LamColors.coral),
    ('stacks', LamColors.coral),
    ('stacks', LamColors.coral),
    ('queues', LamColors.blue),
    ('queues', LamColors.blue),
    ('queues', LamColors.blue),
    ('lists', LamColors.green),
    ('lists', LamColors.green),
    ('hashing', LamColors.teal),
    ('hashing', LamColors.teal),
    ('graphs', LamColors.lavender),
    ('graphs', LamColors.lavender),
  ];

  void _openExperiment(int index) {
    _labGreeted = true;
    setState(() {
      selectedExperiment = experiments[index];
      output = "Press RUN to execute your program...";
    });
  }

  void _showHints(List<String> experimentHints) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.lightbulb_rounded, color: LamColors.yellowDeep),
          const SizedBox(width: 8),
          const Text("hints"),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            experimentHints.length,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LamTag('hint ${i + 1}', color: LamColors.yellow),
                  const SizedBox(width: 8),
                  Expanded(child: Text(experimentHints[i])),
                ],
              ),
            ),
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('got it')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (selectedExperiment == null) {
      return Stack(fit: StackFit.expand, children: [
        MeadowScaffold(
          title: "code lab",
          subtitle: "${experiments.length} C programming experiments",
          showStats: true,
          hills: .16,
          body: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: LamTip('the code lab! where code compiles... eventually.'),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: experiments.length,
                  itemBuilder: (context, index) {
                    final tag = _tags[index % _tags.length];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LamCard(
                        radius: 18,
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        onTap: () => _openExperiment(index),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: LamColors.yellow,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: LamColors.ink, width: 2.2),
                              ),
                              child: Text("${index + 1}", style: LamText.h(17)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    experiments[index].toLowerCase(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: LamText.h(16.5),
                                  ),
                                  const SizedBox(height: 5),
                                  LamTag(tag.$1, color: tag.$2),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: LamColors.ink),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        if (!_labGreeted) const MrLam('lab'),
      ]);
    }

    final experimentHints = hints[selectedExperiment] ??
        [
          "Read the experiment carefully.",
          "Use the required data structure.",
          "Test with different inputs.",
        ];
    final number = experiments.indexOf(selectedExperiment!) + 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() {
            selectedExperiment = null;
          });
        }
      },
      child: MeadowScaffold(
        title: selectedExperiment!,
        subtitle: "experiment $number of ${experiments.length}",
        hills: .1,
        flowers: 4,
        onBack: () {
          setState(() {
            selectedExperiment = null;
          });
        },
        actions: [
          Tooltip(
            message: 'Hints',
            child: LamCircleButton(
              onTap: () => _showHints(experimentHints),
              child: const Icon(Icons.lightbulb_rounded, color: LamColors.yellowDeep, size: 22),
            ),
          ),
        ],
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                  child: Chalkboard(
                    fileName: 'main.c',
                    expand: true,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                    child: TextField(
                      controller: codeController,
                      expands: true,
                      maxLines: null,
                      minLines: null,
                      cursorColor: LamColors.yellow,
                      style: LamText.code(13.5),
                      decoration: const InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.all(4),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: GestureDetector(
                  onTap: () => _showHints(experimentHints),
                  child: Row(children: [
                    LamChip(
                      leading: const Icon(Icons.lightbulb_rounded, size: 16, color: LamColors.yellowDeep),
                      label: 'hint 1 of ${experimentHints.length}',
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        experimentHints.first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LamText.b(13, color: LamColors.skyText),
                      ),
                    ),
                  ]),
                ),
              ),
              Container(
                height: 200,
                margin: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: LamCard(
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text("output", style: LamText.h(17)),
                          const Spacer(),
                          SizedBox(
                            width: 120,
                            child: LamPill(
                              label: isRunning ? "running" : "run",
                              icon: isRunning ? null : Icons.play_arrow_rounded,
                              height: 42,
                              fontSize: 18,
                              onTap: isRunning ? null : runCode,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 14),
                      Expanded(
                        child: SingleChildScrollView(
                          child: SizedBox(
                            width: double.infinity,
                            child: SelectableText(
                              output,
                              style: LamText.code(13, color: LamColors.ink),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
