import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class LinkedListAnimateScreen extends StatefulWidget {
  const LinkedListAnimateScreen({super.key});
  @override
  State<LinkedListAnimateScreen> createState() =>
      _LinkedListAnimateScreenState();
}
class _LinkedListAnimateScreenState
    extends State<LinkedListAnimateScreen> {
  List<int?> linkedList = [];
  bool linkedListCreated = false;
  int? highlightedIndex;
  final TextEditingController controller = TextEditingController();
  Future<int?> askNumber(String title, String hint) async {
    controller.clear();
    return showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  int.tryParse(controller.text),
                );
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }
  Future<void> createLinkedList() async {
    int? size = await askNumber(
      "Create Linked List",
      "Enter number of nodes",
    );
    if (size == null || size <= 0) {
      return;
    }
    setState(() {
      linkedList = List.generate(
        size,
        (index) => null,
      );
      linkedListCreated = true;
      highlightedIndex = null;
    });
  }
  Future<void> addValue() async {
    if (!linkedListCreated) return;
    int? index = await askNumber(
      "Add Node",
      "Enter node position",
    );
    if (index == null ||
        index < 0 ||
        index >= linkedList.length) {
      return;
    }
    int? value = await askNumber(
      "Add Node",
      "Enter node value",
    );
    if (value == null) return;
    setState(() {
      linkedList[index] = value;
    });
  }
  Future<void> deleteValue() async {
    if (!linkedListCreated) return;
    int? index = await askNumber(
      "Delete Node",
      "Enter node position",
    );
    if (index == null ||
        index < 0 ||
        index >= linkedList.length) {
      return;
    }
    setState(() {
      linkedList[index] = null;
    });
  }
  Future<void> traverse() async {
    if (!linkedListCreated) return;
    int? index = await askNumber(
      "Traverse Linked List",
      "Enter node position",
    );
    if (index == null ||
        index < 0 ||
        index >= linkedList.length) {
      return;
    }
    if (linkedList[index] == null) {
      return;
    }
    setState(() {
      highlightedIndex = index;
    });
    await Future.delayed(
      const Duration(seconds: 2),
    );
    if (!mounted) return;
    setState(() {
      highlightedIndex = null;
    });
  }
  void finishModule() {
    Progress.markLinkedListAnimateCompleted();
    popToBuilding(context);
  }
  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: "Animate Linked List",
      subtitle: "create · add · delete · traverse",
      showStats: true,
      hills: .14,
      seed: 62,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 6),
            Expanded(
              child: LamCard(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text("linked list canvas", style: LamText.h(19)),
                        const Spacer(),
                        if (linkedListCreated)
                          Text("nodes = ${linkedList.length}", style: LamText.code(12.5, color: LamColors.ink)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: const ScrollBehavior().copyWith(
                          overscroll: false,
                        ),
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Center(
                            child: _buildLinkedListCanvas(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ActionButton(
                          text: "Create",
                          icon: Icons.add_box_rounded,
                          color: LamColors.blue,
                          onTap: linkedListCreated ? null : createLinkedList,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ActionButton(
                          text: "Add",
                          icon: Icons.add_circle_rounded,
                          color: LamColors.yellow,
                          onTap: addValue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ActionButton(
                          text: "Delete",
                          icon: Icons.delete_rounded,
                          color: LamColors.coral,
                          onTap: deleteValue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ActionButton(
                          text: "Traverse",
                          icon: Icons.arrow_forward_rounded,
                          color: LamColors.green,
                          onTap: traverse,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: LamPill(
                label: "DONE",
                icon: Icons.check_circle_rounded,
                height: 58,
                onTap: finishModule,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkedListCanvas() {
    if (!linkedListCreated) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text(
          "Create a linked list to begin",
          textAlign: TextAlign.center,
          style: LamText.h(18, color: LamColors.lockedText, weight: FontWeight.w700),
        ),
      );
    }
    if (linkedList.isEmpty) {
      return Text(
        "HEAD → NULL",
        style: LamText.h(20),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const ClampingScrollPhysics(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildHeadLabel(),
          _buildArrow(),
          for (int i = 0; i < linkedList.length; i++) ...[
            LinkedListNodeBox(
              value: linkedList[i],
              highlighted: highlightedIndex == i,
              index: i,
            ),
            if (i != linkedList.length - 1) _buildArrow(),
          ],
          _buildArrow(),
          _buildNullBox(),
        ],
      ),
    );
  }

  Widget _buildHeadLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LamColors.lavender,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LamColors.ink, width: 2.5),
      ),
      child: Text("HEAD", style: LamText.h(16)),
    );
  }

  Widget _buildArrow() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Icon(
        Icons.arrow_forward_rounded,
        size: 28,
        color: LamColors.ink,
      ),
    );
  }

  Widget _buildNullBox() {
    return Container(
      width: 72,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LamColors.locked,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LamColors.lockedLine, width: 2.5),
      ),
      child: Text("NULL", style: LamText.h(16, color: LamColors.lockedText)),
    );
  }
}

class LinkedListNodeBox extends StatelessWidget {
  final int? value;
  final bool highlighted;
  final int index;

  const LinkedListNodeBox({
    super.key,
    required this.value,
    required this.highlighted,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 92,
      height: 74,
      transform: Matrix4.translationValues(0, highlighted ? -6 : 0, 0),
      decoration: BoxDecoration(
        color: highlighted
            ? LamColors.yellow
            : value == null
                ? Colors.white
                : LamColors.green,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LamColors.ink, width: 2.8),
        boxShadow: highlighted
            ? const [BoxShadow(color: Color(0x73FF8A3D), spreadRadius: 5)]
            : const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 4))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("node $index", style: LamText.small(color: LamColors.muted)),
          const SizedBox(height: 4),
          Text(
            value == null ? "EMPTY" : "$value",
            style: LamText.h(value == null ? 15 : 22, color: value == null ? const Color(0xFFB5AEA2) : LamColors.ink),
          ),
        ],
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const ActionButton({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LamPill(
      label: text,
      icon: icon,
      color: color,
      height: 54,
      fontSize: 19,
      onTap: onTap,
    );
  }
}
