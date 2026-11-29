import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class TreeAnimateScreen extends StatefulWidget {
  const TreeAnimateScreen({super.key});
  @override
  State<TreeAnimateScreen> createState() => _TreeAnimateScreenState();
}
class _TreeAnimateScreenState extends State<TreeAnimateScreen> {
  // ==========================================================
  // TREE NODE
  // ==========================================================
  TreeNode? root;
  bool treeCreated = false;
  bool showCreateInput = false;
  bool showInsertInput = false;
  bool showSearchInput = false;
  bool showDeleteInput = false;
  bool showTreeDetails = false;
  String message = "";
  final TextEditingController valueController =
      TextEditingController();
  // ==========================================================
  // DISPOSE
  // ==========================================================
  @override
  void dispose() {
    valueController.dispose();
    super.dispose();
  }
  // ==========================================================
  // BUILD
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: "Animate Tree",
      subtitle: 'create · insert · search · delete',
      showStats: true,
      hills: .1,
      seed: 64,
      body: SafeArea(
        child: Column(
          children: [
            if (message.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(
                  12,
                  10,
                  12,
                  0,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Expanded(
              child: Center(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: 0.08,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Tree Canvas",
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                          ),
                          if (treeCreated)
                            Text(
                              "Nodes: ${_countNodes(root)}",
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: LamColors.muted, fontFamily: LamText.display,),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: _buildTreeCanvas(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (showCreateInput)
              _buildInputPanel(
                title: "Create Tree",
                hint: "Tap CREATE TREE to begin",
                buttonText: "CREATE TREE",
                buttonColor: LamColors.green,
                onSubmit: _confirmCreateTree,
                onCancel: () {
                  setState(() {
                    showCreateInput = false;
                  });
                },
              ),
            if (showInsertInput)
              _buildInputPanel(
                title: "Insert Node",
                hint: "Enter value",
                buttonText: "INSERT",
                buttonColor: LamColors.blue,
                onSubmit: _confirmInsert,
                onCancel: () {
                  setState(() {
                    showInsertInput = false;
                    valueController.clear();
                  });
                },
              ),
            if (showSearchInput)
              _buildInputPanel(
                title: "Search Node",
                hint: "Enter value to search",
                buttonText: "SEARCH",
                buttonColor: LamColors.orange,
                onSubmit: _confirmSearch,
                onCancel: () {
                  setState(() {
                    showSearchInput = false;
                    valueController.clear();
                  });
                },
              ),
            if (showDeleteInput)
              _buildInputPanel(
                title: "Delete Node",
                hint: "Enter value to delete",
                buttonText: "DELETE",
                buttonColor: LamColors.coral,
                onSubmit: _confirmDelete,
                onCancel: () {
                  setState(() {
                    showDeleteInput = false;
                    valueController.clear();
                  });
                },
              ),
            if (showTreeDetails)
              _buildTreeDetails(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      label: "CREATE",
                      icon: Icons.add_box,
                      color: LamColors.green,
                      onPressed: treeCreated
                          ? null
                          : _startCreate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      label: "INSERT",
                      icon: Icons.add,
                      color: LamColors.blue,
                      onPressed: treeCreated
                          ? _startInsert
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      label: "SEARCH",
                      icon: Icons.search,
                      color: LamColors.orange,
                      onPressed: treeCreated
                          ? _startSearch
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      label: "DELETE",
                      icon: Icons.delete,
                      color: LamColors.coral,
                      onPressed: treeCreated && root != null
                          ? _startDelete
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed:
                      treeCreated ? _showTree : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamColors.lavender,
                    foregroundColor: LamColors.ink,
                    disabledBackgroundColor: LamColors.locked,
                    disabledForegroundColor: LamColors.lockedText,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.visibility),
                  label: const Text(
                    "SHOW TREE",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _reset,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: LamColors.ink,
                    side: const BorderSide(color: LamColors.ink, width: 2.5),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    "RESET",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _done,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamColors.green,
                    foregroundColor: LamColors.ink,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.check_circle),
                  label: const Text(
                    "DONE",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
  // ==========================================================
  // TREE CANVAS
  // ==========================================================
  Widget _buildTreeCanvas() {
    if (!treeCreated) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree_outlined,
              size: 60,
              color: LamColors.lockedLine,
            ),
            SizedBox(height: 12),
            Text(
              "No Tree Created",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: LamColors.muted, fontFamily: LamText.display,),
            ),
            SizedBox(height: 5),
            Text(
              "Tap CREATE to begin",
              style: TextStyle(
                fontSize: 14,
                color: LamColors.muted,
              ),
            ),
          ],
        ),
      );
    }
    if (root == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree,
              size: 55,
              color: LamColors.lockedLine,
            ),
            SizedBox(height: 10),
            Text(
              "Tree is Empty",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: LamColors.muted, fontFamily: LamText.display,),
            ),
            SizedBox(height: 5),
            Text(
              "Insert a value to create the root",
              style: TextStyle(
                fontSize: 14,
                color: LamColors.muted,
              ),
            ),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _buildTreeNode(root!),
        ),
      ),
    );
  }
  // ==========================================================
  // TREE NODE VISUAL
  // ==========================================================
  Widget _buildTreeNode(
    TreeNode node, {
    double levelWidth = 220,
  }) {
    final bool hasLeft = node.left != null;
    final bool hasRight = node.right != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // NODE
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: LamColors.orange,
            shape: BoxShape.circle,
            border: Border.all(
              color: LamColors.ink,
              width: 3,
            ),
          ),
          child: Text(
            node.value.toString(),
            style: const TextStyle(
              color: LamColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
        ),
        // CONNECTIONS
        if (hasLeft || hasRight)
          SizedBox(
            width: levelWidth,
            height: 40,
            child: CustomPaint(
              painter: TreeConnectionPainter(
                hasLeft: hasLeft,
                hasRight: hasRight,
              ),
            ),
          ),
        // CHILDREN
        if (hasLeft || hasRight)
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: levelWidth / 2,
                child: hasLeft
                    ? _buildTreeNode(
                        node.left!,
                        levelWidth: levelWidth / 1.8,
                      )
                    : const SizedBox(),
              ),
              SizedBox(
                width: levelWidth / 2,
                child: hasRight
                    ? _buildTreeNode(
                        node.right!,
                        levelWidth: levelWidth / 1.8,
                      )
                    : const SizedBox(),
              ),
            ],
          ),
      ],
    );
  }
  // ==========================================================
  // INPUT PANEL
  // ==========================================================
  Widget _buildInputPanel({
    required String title,
    required String hint,
    required String buttonText,
    required Color buttonColor,
    required VoidCallback onSubmit,
    required VoidCallback onCancel,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        12,
        0,
        12,
        8,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: valueController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: LamColors.ink,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  onPressed: onCancel,
                  child: const Text("CANCEL"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ==========================================================
  // TREE DETAILS
  // ==========================================================
  Widget _buildTreeDetails() {
    final List<int> preorder = [];
    final List<int> inorder = [];
    final List<int> postorder = [];
    _preorder(root, preorder);
    _inorder(root, inorder);
    _postorder(root, postorder);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        12,
        0,
        12,
        8,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF2EEFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            "TREE TRAVERSALS",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: LamColors.ink, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 8),
          Text(
            "Preorder: ${preorder.isEmpty ? "Empty" : preorder.join(" → ")}",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 5),
          Text(
            "Inorder: ${inorder.isEmpty ? "Empty" : inorder.join(" → ")}",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 5),
          Text(
            "Postorder: ${postorder.isEmpty ? "Empty" : postorder.join(" → ")}",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 5),
          Text(
            "Nodes: ${_countNodes(root)}",
            style: const TextStyle(
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
  // ==========================================================
  // ACTION BUTTON
  // ==========================================================
  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: LamColors.ink,
          disabledBackgroundColor: LamColors.locked,
          disabledForegroundColor: LamColors.lockedText,
          shape: const StadiumBorder(),
        ),
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800, fontFamily: LamText.display,),
        ),
      ),
    );
  }
  // ==========================================================
  // CREATE TREE
  // ==========================================================
  void _startCreate() {
    setState(() {
      showCreateInput = true;
      showInsertInput = false;
      showSearchInput = false;
      showDeleteInput = false;
      showTreeDetails = false;
      message = "";
    });
  }
  void _confirmCreateTree() {
    setState(() {
      root = null;
      treeCreated = true;
      showCreateInput = false;
      showInsertInput = false;
      showSearchInput = false;
      showDeleteInput = false;
      showTreeDetails = false;
      message = "Binary Search Tree created.";
    });
  }
  // ==========================================================
  // INSERT
  // ==========================================================
  void _startInsert() {
    setState(() {
      showInsertInput = true;
      showCreateInput = false;
      showSearchInput = false;
      showDeleteInput = false;
      showTreeDetails = false;
      message = "";
      valueController.clear();
    });
  }
  void _confirmInsert() {
    final int? value = int.tryParse(
      valueController.text.trim(),
    );
    if (value == null) {
      setState(() {
        message = "Please enter a valid integer.";
      });
      return;
    }
    if (_contains(root, value)) {
      setState(() {
        message = "$value already exists in the tree.";
        showInsertInput = false;
      });
      valueController.clear();
      return;
    }
    setState(() {
      root = _insert(root, value);
      showInsertInput = false;
      showTreeDetails = false;
      message = "$value inserted into the tree.";
    });
    valueController.clear();
  }
  // ==========================================================
  // SEARCH
  // ==========================================================
  void _startSearch() {
    setState(() {
      showSearchInput = true;
      showCreateInput = false;
      showInsertInput = false;
      showDeleteInput = false;
      showTreeDetails = false;
      message = "";
      valueController.clear();
    });
  }
  void _confirmSearch() {
    final int? value = int.tryParse(
      valueController.text.trim(),
    );
    if (value == null) {
      setState(() {
        message = "Please enter a valid integer.";
      });
      return;
    }
    final bool found = _contains(root, value);
    setState(() {
      showSearchInput = false;
      message = found
          ? "$value was found in the tree."
          : "$value was not found in the tree.";
    });
    valueController.clear();
  }
  // ==========================================================
  // DELETE
  // ==========================================================
  void _startDelete() {
    setState(() {
      showDeleteInput = true;
      showCreateInput = false;
      showInsertInput = false;
      showSearchInput = false;
      showTreeDetails = false;
      message = "";
      valueController.clear();
    });
  }
  void _confirmDelete() {
    final int? value = int.tryParse(
      valueController.text.trim(),
    );
    if (value == null) {
      setState(() {
        message = "Please enter a valid integer.";
      });
      return;
    }
    if (!_contains(root, value)) {
      setState(() {
        showDeleteInput = false;
        message = "$value is not present in the tree.";
      });
      valueController.clear();
      return;
    }
    setState(() {
      root = _delete(root, value);
      showDeleteInput = false;
      showTreeDetails = false;
      message = "$value deleted from the tree.";
    });
    valueController.clear();
  }
  // ==========================================================
  // SHOW TREE
  // ==========================================================
  void _showTree() {
    setState(() {
      showTreeDetails = !showTreeDetails;
      showCreateInput = false;
      showInsertInput = false;
      showSearchInput = false;
      showDeleteInput = false;
      if (showTreeDetails) {
        message = "";
      }
    });
  }
  // ==========================================================
  // RESET
  // ==========================================================
  void _reset() {
    setState(() {
      root = null;
      treeCreated = false;
      showCreateInput = false;
      showInsertInput = false;
      showSearchInput = false;
      showDeleteInput = false;
      showTreeDetails = false;
      message = "Tree has been reset.";
    });
    valueController.clear();
  }
  // ==========================================================
  // DONE
  // ==========================================================
  void _done() {
    if (!treeCreated) {
      setState(() {
        message =
            "Create a tree before completing Animate.";
      });
      return;
    }
    Progress.markTreeAnimateCompleted();
    popToBuilding(context);
  }
  // ==========================================================
  // BST INSERT
  // ==========================================================
  TreeNode _insert(TreeNode? node, int value) {
    if (node == null) {
      return TreeNode(value);
    }
    if (value < node.value) {
      node.left = _insert(node.left, value);
    } else if (value > node.value) {
      node.right = _insert(node.right, value);
    }
    return node;
  }
  // ==========================================================
  // SEARCH
  // ==========================================================
  bool _contains(TreeNode? node, int value) {
    if (node == null) {
      return false;
    }
    if (value == node.value) {
      return true;
    }
    if (value < node.value) {
      return _contains(node.left, value);
    }
    return _contains(node.right, value);
  }
  // ==========================================================
  // DELETE
  // ==========================================================
  TreeNode? _delete(TreeNode? node, int value) {
    if (node == null) {
      return null;
    }
    if (value < node.value) {
      node.left = _delete(node.left, value);
    } else if (value > node.value) {
      node.right = _delete(node.right, value);
    } else {
      // No child
      if (node.left == null && node.right == null) {
        return null;
      }
      // Only right child
      if (node.left == null) {
        return node.right;
      }
      // Only left child
      if (node.right == null) {
        return node.left;
      }
      // Two children
      final int successor =
          _findMinimum(node.right!).value;
      node.value = successor;
      node.right = _delete(
        node.right,
        successor,
      );
    }
    return node;
  }
  // ==========================================================
  // FIND MINIMUM
  // ==========================================================
  TreeNode _findMinimum(TreeNode node) {
    TreeNode current = node;
    while (current.left != null) {
      current = current.left!;
    }
    return current;
  }
  // ==========================================================
  // COUNT NODES
  // ==========================================================
  int _countNodes(TreeNode? node) {
    if (node == null) {
      return 0;
    }
    return 1 +
        _countNodes(node.left) +
        _countNodes(node.right);
  }
  // ==========================================================
  // PREORDER
  // ==========================================================
  void _preorder(
    TreeNode? node,
    List<int> result,
  ) {
    if (node == null) {
      return;
    }
    result.add(node.value);
    _preorder(node.left, result);
    _preorder(node.right, result);
  }
  // ==========================================================
  // INORDER
  // ==========================================================
  void _inorder(
    TreeNode? node,
    List<int> result,
  ) {
    if (node == null) {
      return;
    }
    _inorder(node.left, result);
    result.add(node.value);
    _inorder(node.right, result);
  }
  // ==========================================================
  // POSTORDER
  // ==========================================================
  void _postorder(
    TreeNode? node,
    List<int> result,
  ) {
    if (node == null) {
      return;
    }
    _postorder(node.left, result);
    _postorder(node.right, result);
    result.add(node.value);
  }
}
// ============================================================
// TREE NODE MODEL
// ============================================================
class TreeNode {
  int value;
  TreeNode? left;
  TreeNode? right;
  TreeNode(this.value);
}
// ============================================================
// TREE CONNECTION PAINTER
// ============================================================
class TreeConnectionPainter extends CustomPainter {
  final bool hasLeft;
  final bool hasRight;
  TreeConnectionPainter({
    required this.hasLeft,
    required this.hasRight,
  });
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final Paint paint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final double centerX = size.width / 2;
    if (hasLeft) {
      canvas.drawLine(
        Offset(centerX, 0),
        Offset(size.width * 0.25, size.height),
        paint,
      );
    }
    if (hasRight) {
      canvas.drawLine(
        Offset(centerX, 0),
        Offset(size.width * 0.75, size.height),
        paint,
      );
    }
  }
  @override
  bool shouldRepaint(
    covariant TreeConnectionPainter oldDelegate,
  ) {
    return oldDelegate.hasLeft != hasLeft ||
        oldDelegate.hasRight != hasRight;
  }
}