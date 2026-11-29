import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class GraphAnimateScreen extends StatefulWidget {
  const GraphAnimateScreen({super.key});
  @override
  State<GraphAnimateScreen> createState() =>
      _GraphAnimateScreenState();
}
class _GraphAnimateScreenState extends State<GraphAnimateScreen> {
  final List<String> vertices = [];
  final List<_GraphEdge> edges = [];
  bool graphCreated = false;
  bool showVertexInput = false;
  bool showEdgeInput = false;
  bool showGraphDetails = false;
  String message = '';
  final TextEditingController vertexController =
      TextEditingController();
  final TextEditingController fromController =
      TextEditingController();
  final TextEditingController toController =
      TextEditingController();
  @override
  void dispose() {
    vertexController.dispose();
    fromController.dispose();
    toController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: 'Animate Graph',
      subtitle: 'create · vertex · edge',
      showStats: true,
      hills: .1,
      seed: 63,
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
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Graph Canvas',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                        ),
                        if (graphCreated)
                          Text(
                            'V: ${vertices.length}   E: ${edges.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: LamColors.muted, fontFamily: LamText.display,),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _buildGraphCanvas(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (showVertexInput)
              _buildVertexInput(),
            if (showEdgeInput)
              _buildEdgeInput(),
            if (showGraphDetails)
              _buildGraphDetails(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      label: 'CREATE',
                      icon: Icons.add_box,
                      color: LamColors.green,
                      onPressed:
                          graphCreated ? null : _createGraph,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      label: 'VERTEX',
                      icon: Icons.circle,
                      color: LamColors.blue,
                      onPressed:
                          graphCreated ? _startVertex : null,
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
                      label: 'EDGE',
                      icon: Icons.share,
                      color: LamColors.orange,
                      onPressed:
                          graphCreated ? _startEdge : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      label: 'DELETE VERTEX',
                      icon: Icons.delete,
                      color: LamColors.coral,
                      onPressed:
                          graphCreated && vertices.isNotEmpty
                              ? _deleteVertex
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
                      graphCreated ? _showGraph : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamColors.lavender,
                    foregroundColor: LamColors.ink,
                    disabledBackgroundColor: LamColors.locked,
                    disabledForegroundColor: LamColors.lockedLine,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.visibility),
                  label: const Text(
                    'SHOW GRAPH',
                    style: TextStyle(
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
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'RESET',
                    style: TextStyle(
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: LamColors.ink,
                    side: const BorderSide(color: LamColors.ink, width: 2.5),
                    shape: const StadiumBorder(),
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
                  icon: const Icon(Icons.check_circle),
                  label: const Text(
                    'DONE',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamColors.yellow,
                    foregroundColor: LamColors.ink,
                    shape: const StadiumBorder(),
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
  // GRAPH CANVAS
  // ==========================================================
  Widget _buildGraphCanvas() {
    if (!graphCreated) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.hub,
              size: 65,
              color: LamColors.lockedLine,
            ),
            SizedBox(height: 12),
            Text(
              'No Graph Created',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: LamColors.muted, fontFamily: LamText.display,),
            ),
            SizedBox(height: 5),
            Text(
              'Tap CREATE to begin',
              style: TextStyle(
                color: LamColors.muted,
              ),
            ),
          ],
        ),
      );
    }
    if (vertices.isEmpty) {
      return const Center(
        child: Text(
          'Graph is Empty\nAdd vertices to begin.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            color: LamColors.muted,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 15),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 18,
            runSpacing: 20,
            children: vertices.map(_vertexBox).toList(),
          ),
          const SizedBox(height: 25),
          if (edges.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const Text(
                    'EDGES',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: LamColors.ink, fontFamily: LamText.display,),
                  ),
                  const SizedBox(height: 8),
                  ...edges.map(
                    (edge) => Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        '${edge.from}  ───  ${edge.to}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
  Widget _vertexBox(String value) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 65,
      height: 65,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LamColors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: LamColors.ink, width: 2.8),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.25),
            blurRadius: 10,
          ),
        ],
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: LamColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800, fontFamily: LamText.display,),
      ),
    );
  }
  // ==========================================================
  // VERTEX INPUT
  // ==========================================================
  Widget _buildVertexInput() {
    return _inputPanel(
      title: 'Add Vertex',
      hint: 'Enter vertex name',
      controller: vertexController,
      buttonText: 'ADD VERTEX',
      color: LamColors.blue,
      onSubmit: _addVertex,
      onCancel: () {
        setState(() {
          showVertexInput = false;
          vertexController.clear();
        });
      },
    );
  }
  // ==========================================================
  // EDGE INPUT
  // ==========================================================
  Widget _buildEdgeInput() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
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
          const Text(
            'Add Edge',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: fromController,
                  decoration: InputDecoration(
                    hintText: 'From',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward),
              ),
              Expanded(
                child: TextField(
                  controller: toController,
                  decoration: InputDecoration(
                    hintText: 'To',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _addEdge,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamColors.orange,
                    foregroundColor: LamColors.ink,
                  ),
                  child: const Text(
                    'ADD EDGE',
                    style: TextStyle(
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    showEdgeInput = false;
                    fromController.clear();
                    toController.clear();
                  });
                },
                child: const Text('CANCEL'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ==========================================================
  // INPUT PANEL
  // ==========================================================
  Widget _inputPanel({
    required String title,
    required String hint,
    required TextEditingController controller,
    required String buttonText,
    required Color color,
    required VoidCallback onSubmit,
    required VoidCallback onCancel,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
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
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: LamColors.ink,
                  ),
                  child: Text(
                    buttonText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onCancel,
                child: const Text('CANCEL'),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ==========================================================
  // GRAPH DETAILS
  // ==========================================================
  Widget _buildGraphDetails() {
    final String vertexText = vertices.isEmpty
        ? 'None'
        : vertices.join(' → ');
    final String edgeText = edges.isEmpty
        ? 'None'
        : edges
            .map(
              (edge) => '${edge.from}-${edge.to}',
            )
            .join(', ');
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF2EEFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GRAPH DETAILS',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: LamColors.ink, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 7),
          Text(
            'Vertices: $vertexText',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Edges: $edgeText',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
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
          disabledForegroundColor: LamColors.lockedLine,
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
  // CREATE GRAPH
  // ==========================================================
  void _createGraph() {
    setState(() {
      graphCreated = true;
      vertices.clear();
      edges.clear();
      message = 'Graph created successfully.';
    });
  }
  // ==========================================================
  // START VERTEX
  // ==========================================================
  void _startVertex() {
    setState(() {
      showVertexInput = true;
      showEdgeInput = false;
      showGraphDetails = false;
      message = '';
    });
  }
  // ==========================================================
  // ADD VERTEX
  // ==========================================================
  void _addVertex() {
    final String value = vertexController.text.trim();
    if (value.isEmpty) {
      setState(() {
        message = 'Please enter a vertex.';
      });
      return;
    }
    if (vertices.contains(value)) {
      setState(() {
        message = 'Vertex $value already exists.';
      });
      return;
    }
    setState(() {
      vertices.add(value);
      showVertexInput = false;
      showGraphDetails = false;
      message = 'Vertex $value added.';
    });
    vertexController.clear();
  }
  // ==========================================================
  // START EDGE
  // ==========================================================
  void _startEdge() {
    if (vertices.length < 2) {
      setState(() {
        message =
            'Add at least two vertices before creating an edge.';
      });
      return;
    }
    setState(() {
      showEdgeInput = true;
      showVertexInput = false;
      showGraphDetails = false;
      message = '';
    });
  }
  // ==========================================================
  // ADD EDGE
  // ==========================================================
  void _addEdge() {
    final String from = fromController.text.trim();
    final String to = toController.text.trim();
    if (from.isEmpty || to.isEmpty) {
      setState(() {
        message = 'Enter both vertices.';
      });
      return;
    }
    if (!vertices.contains(from) ||
        !vertices.contains(to)) {
      setState(() {
        message =
            'Both vertices must exist in the graph.';
      });
      return;
    }
    if (from == to) {
      setState(() {
        message = 'Self-loop is not allowed here.';
      });
      return;
    }
    final bool exists = edges.any(
      (edge) =>
          (edge.from == from && edge.to == to) ||
          (edge.from == to && edge.to == from),
    );
    if (exists) {
      setState(() {
        message = 'This edge already exists.';
      });
      return;
    }
    setState(() {
      edges.add(
        _GraphEdge(
          from: from,
          to: to,
        ),
      );
      showEdgeInput = false;
      showGraphDetails = false;
      message = 'Edge $from → $to added.';
    });
    fromController.clear();
    toController.clear();
  }
  // ==========================================================
  // DELETE VERTEX
  // ==========================================================
  void _deleteVertex() {
    if (vertices.isEmpty) {
      return;
    }
    final String removed = vertices.removeLast();
    edges.removeWhere(
      (edge) =>
          edge.from == removed ||
          edge.to == removed,
    );
    setState(() {
      showGraphDetails = false;
      message = 'Vertex $removed deleted.';
    });
  }
  // ==========================================================
  // SHOW GRAPH
  // ==========================================================
  void _showGraph() {
    setState(() {
      showGraphDetails = !showGraphDetails;
      showVertexInput = false;
      showEdgeInput = false;
      if (showGraphDetails) {
        message = '';
      }
    });
  }
  // ==========================================================
  // RESET
  // ==========================================================
  void _reset() {
    setState(() {
      vertices.clear();
      edges.clear();
      graphCreated = false;
      showVertexInput = false;
      showEdgeInput = false;
      showGraphDetails = false;
      message = 'Graph has been reset.';
    });
    vertexController.clear();
    fromController.clear();
    toController.clear();
  }
  // ==========================================================
  // DONE
  // ==========================================================
  void _done() {
    if (!graphCreated || vertices.isEmpty) {
      setState(() {
        message =
            'Create a graph and add at least one vertex before completing Animate.';
      });
      return;
    }
    Progress.markGraphAnimateCompleted();
    popToBuilding(context);
  }
}
// ==========================================================
// EDGE MODEL
// ==========================================================
class _GraphEdge {
  final String from;
  final String to;
  const _GraphEdge({
    required this.from,
    required this.to,
  });
}