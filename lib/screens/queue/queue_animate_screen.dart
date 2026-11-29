import 'package:flutter/material.dart';
import '../../utils/nav.dart';
import '../../utils/progress.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meadow.dart';
class QueueAnimateScreen extends StatefulWidget {
  const QueueAnimateScreen({super.key});
  @override
  State<QueueAnimateScreen> createState() =>
      _QueueAnimateScreenState();
}
class _QueueAnimateScreenState extends State<QueueAnimateScreen> {
  // ==========================================================
  // QUEUE DATA
  // ==========================================================
  final List<int> queue = [];
  int? capacity;
  bool queueCreated = false;
  bool showCreateInput = false;
  bool showEnqueueInput = false;
  bool showQueueDetails = false;
  String message = "";
  final TextEditingController capacityController =
      TextEditingController();
  final TextEditingController valueController =
      TextEditingController();
  // ==========================================================
  // DISPOSE
  // ==========================================================
  @override
  void dispose() {
    capacityController.dispose();
    valueController.dispose();
    super.dispose();
  }
  // ==========================================================
  // BUILD
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return MeadowScaffold(
      title: "Animate Queue",
      subtitle: 'enqueue · dequeue · front',
      showStats: true,
      hills: .1,
      seed: 66,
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
                  width: 350,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  padding: const EdgeInsets.all(18),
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
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Queue Canvas",
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
                          ),
                          if (queueCreated)
                            Text(
                              "${queue.length}/${capacity ?? 0}",
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: LamColors.muted, fontFamily: LamText.display,),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: _buildQueueCanvas(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (showCreateInput)
              _buildInputPanel(
                title: "Create Queue",
                hint: "Enter queue capacity",
                controller: capacityController,
                buttonText: "CREATE QUEUE",
                buttonColor: LamColors.green,
                onSubmit: _confirmCreateQueue,
                onCancel: () {
                  setState(() {
                    showCreateInput = false;
                    capacityController.clear();
                  });
                },
              ),
            if (showEnqueueInput)
              _buildInputPanel(
                title: "Enqueue Element",
                hint: "Enter value",
                controller: valueController,
                buttonText: "ENQUEUE",
                buttonColor: LamColors.blue,
                onSubmit: _confirmEnqueue,
                onCancel: () {
                  setState(() {
                    showEnqueueInput = false;
                    valueController.clear();
                  });
                },
              ),
            if (showQueueDetails)
              _buildQueueDetails(),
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
                      onPressed: queueCreated
                          ? null
                          : _startCreate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      label: "ENQUEUE",
                      icon: Icons.arrow_forward,
                      color: LamColors.blue,
                      onPressed: queueCreated
                          ? _startEnqueue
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
                      label: "DEQUEUE",
                      icon: Icons.arrow_back,
                      color: LamColors.orange,
                      onPressed:
                          queueCreated && queue.isNotEmpty
                              ? _dequeue
                              : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      label: "DELETE",
                      icon: Icons.delete,
                      color: LamColors.coral,
                      onPressed:
                          queueCreated ? _deleteQueue : null,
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
                      queueCreated ? _showQueue : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LamColors.lavender,
                    foregroundColor: LamColors.ink,
                    disabledBackgroundColor: LamColors.locked,
                    disabledForegroundColor: LamColors.lockedText,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.visibility),
                  label: const Text(
                    "SHOW QUEUE",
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
  // QUEUE CANVAS
  // ==========================================================
  Widget _buildQueueCanvas() {
    if (!queueCreated) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.queue,
              size: 60,
              color: LamColors.lockedLine,
            ),
            SizedBox(height: 12),
            Text(
              "No Queue Created",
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ----------------------------------------
        // FRONT
        // ----------------------------------------
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.arrow_forward,
              color: LamColors.ink,
              size: 20,
            ),
            SizedBox(width: 5),
            Text(
              "FRONT",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: LamColors.ink, fontFamily: LamText.display,),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // ----------------------------------------
        // QUEUE
        // ----------------------------------------
        Expanded(
          child: queue.isEmpty
              ? const Center(
                  child: Text(
                    "Queue is Empty",
                    style: TextStyle(
                      fontSize: 16,
                      color: LamColors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      ...queue.map(
                        (value) => _queueBox(value),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 12),
        // ----------------------------------------
        // REAR
        // ----------------------------------------
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              "REAR",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: LamColors.ink, fontFamily: LamText.display,),
            ),
            SizedBox(width: 5),
            Icon(
              Icons.arrow_forward,
              color: LamColors.ink,
              size: 20,
            ),
          ],
        ),
        const SizedBox(height: 15),
        // ----------------------------------------
        // OPERATION GUIDE
        // ----------------------------------------
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5FD),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            "DEQUEUE ← FRONT     |     REAR → ENQUEUE",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
        ),
      ],
    );
  }
  // ==========================================================
  // QUEUE BOX
  // ==========================================================
  Widget _queueBox(int value) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 70,
      height: 54,
      margin: const EdgeInsets.symmetric(
        horizontal: 3,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LamColors.blue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        value.toString(),
        style: const TextStyle(
          color: LamColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800, fontFamily: LamText.display,),
      ),
    );
  }
  // ==========================================================
  // INPUT PANEL
  // ==========================================================
  Widget _buildInputPanel({
    required String title,
    required String hint,
    required TextEditingController controller,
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
            controller: controller,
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
  // QUEUE DETAILS
  // ==========================================================
  Widget _buildQueueDetails() {
    final String valueText = queue.isEmpty
        ? "Empty"
        : queue.join(" → ");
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
            "FRONT → REAR",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: LamColors.ink, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 6),
          Text(
            valueText,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800, fontFamily: LamText.display,),
          ),
          const SizedBox(height: 5),
          Text(
            "Size: ${queue.length}/${capacity ?? 0}",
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
  // START CREATE
  // ==========================================================
  void _startCreate() {
    setState(() {
      showCreateInput = true;
      showEnqueueInput = false;
      showQueueDetails = false;
      message = "";
    });
  }
  // ==========================================================
  // CONFIRM CREATE
  // ==========================================================
  void _confirmCreateQueue() {
    final int? value = int.tryParse(
      capacityController.text.trim(),
    );
    if (value == null || value <= 0) {
      setState(() {
        message = "Please enter a valid capacity.";
      });
      return;
    }
    setState(() {
      capacity = value;
      queue.clear();
      queueCreated = true;
      showCreateInput = false;
      showEnqueueInput = false;
      showQueueDetails = false;
      message =
          "Queue created with capacity $value.";
    });
    capacityController.clear();
  }
  // ==========================================================
  // START ENQUEUE
  // ==========================================================
  void _startEnqueue() {
    if (!queueCreated) {
      return;
    }
    if (capacity != null &&
        queue.length >= capacity!) {
      setState(() {
        message =
            "Queue Overflow! The queue is full.";
      });
      return;
    }
    setState(() {
      showEnqueueInput = true;
      showCreateInput = false;
      showQueueDetails = false;
      message = "";
    });
  }
  // ==========================================================
  // CONFIRM ENQUEUE
  // ==========================================================
  void _confirmEnqueue() {
    final int? value = int.tryParse(
      valueController.text.trim(),
    );
    if (value == null) {
      setState(() {
        message = "Please enter a valid value.";
      });
      return;
    }
    if (capacity != null &&
        queue.length >= capacity!) {
      setState(() {
        showEnqueueInput = false;
        message =
            "Queue Overflow! The queue is full.";
      });
      return;
    }
    setState(() {
      queue.add(value);
      showEnqueueInput = false;
      showQueueDetails = false;
      message =
          "$value enqueued at the REAR.";
    });
    valueController.clear();
  }
  // ==========================================================
  // DEQUEUE
  // ==========================================================
  void _dequeue() {
    if (queue.isEmpty) {
      setState(() {
        message =
            "Queue Underflow! The queue is empty.";
      });
      return;
    }
    final int removedValue = queue.removeAt(0);
    setState(() {
      showQueueDetails = false;
      message =
          "$removedValue dequeued from the FRONT.";
    });
  }
  // ==========================================================
  // DELETE
  // ==========================================================
  void _deleteQueue() {
    setState(() {
      queue.clear();
      capacity = null;
      queueCreated = false;
      showCreateInput = false;
      showEnqueueInput = false;
      showQueueDetails = false;
      message = "Queue deleted.";
    });
    capacityController.clear();
    valueController.clear();
  }
  // ==========================================================
  // SHOW QUEUE
  // ==========================================================
  void _showQueue() {
    setState(() {
      showQueueDetails = !showQueueDetails;
      showCreateInput = false;
      showEnqueueInput = false;
      if (showQueueDetails) {
        message = "";
      }
    });
  }
  // ==========================================================
  // RESET
  // ==========================================================
  void _reset() {
    setState(() {
      queue.clear();
      capacity = null;
      queueCreated = false;
      showCreateInput = false;
      showEnqueueInput = false;
      showQueueDetails = false;
      message = "Queue has been reset.";
    });
    capacityController.clear();
    valueController.clear();
  }
  // ==========================================================
  // DONE
  // ==========================================================
  void _done() {
    if (!queueCreated) {
      setState(() {
        message =
            "Create a queue before completing Animate.";
      });
      return;
    }
    Progress.markQueueAnimateCompleted();
    popToBuilding(context);
  }
}