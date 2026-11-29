import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Learn / animate / master progress for the logged-in student.
///
/// Saved on the device per account (so it survives restarts and two
/// students sharing a phone don't see each other's progress) and merged
/// with the copy the server keeps for the teacher dashboard, so a student
/// who logs in on a new device gets their progress back.
class Progress {
  // ==========================================================
  // ARRAY PROGRESS
  // ==========================================================

  static bool arrayLearnCompleted = false;
  static bool arrayAnimateUnlocked = false;
  static bool arrayAnimateCompleted = false;
  static bool arrayMasterUnlocked = false;
  static bool arrayMasterCompleted = false;

  static void markArrayLearnCompleted() {
    arrayLearnCompleted = true;
    arrayAnimateUnlocked = true;
    _save();
  }

  static void markArrayAnimateCompleted() {
    arrayAnimateCompleted = true;
    arrayMasterUnlocked = true;
    _save();
  }

  static void markMasterCompleted() {
    arrayMasterCompleted = true;
    _save();
  }

  // ==========================================================
  // LINKED LIST PROGRESS
  // ==========================================================

  static bool linkedListLearnCompleted = false;
  static bool linkedListAnimateUnlocked = false;
  static bool linkedListAnimateCompleted = false;
  static bool linkedListMasterUnlocked = false;
  static bool linkedListMasterCompleted = false;

  static void markLinkedListLearnCompleted() {
    linkedListLearnCompleted = true;
    linkedListAnimateUnlocked = true;
    _save();
  }

  static void markLinkedListAnimateCompleted() {
    linkedListAnimateCompleted = true;
    linkedListMasterUnlocked = true;
    _save();
  }

  static void markLinkedListMasterCompleted() {
    linkedListMasterCompleted = true;
    _save();
  }

  // ==========================================================
  // STACK PROGRESS
  // ==========================================================

  static bool stackLearnCompleted = false;
  static bool stackAnimateUnlocked = false;
  static bool stackAnimateCompleted = false;
  static bool stackMasterUnlocked = false;
  static bool stackMasterCompleted = false;

  static void markStackLearnCompleted() {
    stackLearnCompleted = true;
    stackAnimateUnlocked = true;
    _save();
  }

  static void markStackAnimateCompleted() {
    stackAnimateCompleted = true;
    stackMasterUnlocked = true;
    _save();
  }

  static void markStackMasterCompleted() {
    stackMasterCompleted = true;
    _save();
  }

  // ==========================================================
  // QUEUE PROGRESS
  // ==========================================================

  static bool queueLearnCompleted = false;
  static bool queueAnimateUnlocked = false;
  static bool queueAnimateCompleted = false;
  static bool queueMasterUnlocked = false;
  static bool queueMasterCompleted = false;

  static void markQueueLearnCompleted() {
    queueLearnCompleted = true;
    queueAnimateUnlocked = true;
    _save();
  }

  static void markQueueAnimateCompleted() {
    queueAnimateCompleted = true;
    queueMasterUnlocked = true;
    _save();
  }

  static void markQueueMasterCompleted() {
    queueMasterCompleted = true;
    _save();
  }

  // ==========================================================
  // TREE PROGRESS
  // ==========================================================

  static bool treeLearnCompleted = false;
  static bool treeAnimateUnlocked = false;
  static bool treeAnimateCompleted = false;
  static bool treeMasterUnlocked = false;
  static bool treeMasterCompleted = false;

  static void markTreeLearnCompleted() {
    treeLearnCompleted = true;
    treeAnimateUnlocked = true;
    _save();
  }

  static void markTreeAnimateCompleted() {
    treeAnimateCompleted = true;
    treeMasterUnlocked = true;
    _save();
  }

  static void markTreeMasterCompleted() {
    treeMasterCompleted = true;
    _save();
  }

  // ==========================================================
  // GRAPH PROGRESS
  // ==========================================================

  static bool graphLearnCompleted = false;
  static bool graphAnimateUnlocked = false;
  static bool graphAnimateCompleted = false;
  static bool graphMasterUnlocked = false;
  static bool graphMasterCompleted = false;

  static void markGraphLearnCompleted() {
    graphLearnCompleted = true;
    graphAnimateUnlocked = true;
    _save();
  }

  static void markGraphAnimateCompleted() {
    graphAnimateCompleted = true;
    graphMasterUnlocked = true;
    _save();
  }

  static void markGraphMasterCompleted() {
    graphMasterCompleted = true;
    _save();
  }

  // ==========================================================
  // SNAPSHOT (sent to the teacher dashboard)
  // ==========================================================

  static Map<String, Map<String, bool>> snapshot() => {
        'array': {
          'learn': arrayLearnCompleted,
          'animate': arrayAnimateCompleted,
          'master': arrayMasterCompleted,
        },
        'linkedlist': {
          'learn': linkedListLearnCompleted,
          'animate': linkedListAnimateCompleted,
          'master': linkedListMasterCompleted,
        },
        'stack': {
          'learn': stackLearnCompleted,
          'animate': stackAnimateCompleted,
          'master': stackMasterCompleted,
        },
        'queue': {
          'learn': queueLearnCompleted,
          'animate': queueAnimateCompleted,
          'master': queueMasterCompleted,
        },
        'tree': {
          'learn': treeLearnCompleted,
          'animate': treeAnimateCompleted,
          'master': treeMasterCompleted,
        },
        'graph': {
          'learn': graphLearnCompleted,
          'animate': graphAnimateCompleted,
          'master': graphMasterCompleted,
        },
      };

  // ==========================================================
  // SAVE / LOAD (per account)
  // ==========================================================

  static int? _owner;

  static String _key(int id) => 'lamcode_progress_$id';

  /// Everything locked again (used on logout and before loading).
  static void reset() {
    _owner = null;
    arrayLearnCompleted = arrayAnimateUnlocked = arrayAnimateCompleted = false;
    arrayMasterUnlocked = arrayMasterCompleted = false;
    linkedListLearnCompleted = linkedListAnimateUnlocked = linkedListAnimateCompleted = false;
    linkedListMasterUnlocked = linkedListMasterCompleted = false;
    stackLearnCompleted = stackAnimateUnlocked = stackAnimateCompleted = false;
    stackMasterUnlocked = stackMasterCompleted = false;
    queueLearnCompleted = queueAnimateUnlocked = queueAnimateCompleted = false;
    queueMasterUnlocked = queueMasterCompleted = false;
    treeLearnCompleted = treeAnimateUnlocked = treeAnimateCompleted = false;
    treeMasterUnlocked = treeMasterCompleted = false;
    graphLearnCompleted = graphAnimateUnlocked = graphAnimateCompleted = false;
    graphMasterUnlocked = graphMasterCompleted = false;
  }

  /// Loads [studentId]'s saved progress. [server] is the snapshot the server
  /// kept (same shape as [snapshot]); anything finished there counts too.
  static Future<void> loadFor(int? studentId, {Map<String, dynamic>? server}) async {
    reset();
    if (studentId == null) return;
    _owner = studentId;
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key(studentId));
      if (raw != null) _apply(jsonDecode(raw));
    } catch (_) {
      // unreadable save – start fresh
    }
    if (server != null) _apply(server);
    await _save();
  }

  static void _apply(dynamic data) {
    if (data is! Map) return;
    data.forEach((topic, floors) {
      if (floors is! Map) return;
      for (final floor in const ['learn', 'animate', 'master']) {
        if (floors[floor] == true) _complete('$topic', floor);
      }
    });
  }

  /// Marks one floor finished and unlocks the floor above it.
  static void _complete(String topic, String floor) {
    final learn = floor == 'learn', animate = floor == 'animate', master = floor == 'master';
    switch (topic) {
      case 'array':
        if (learn) arrayLearnCompleted = arrayAnimateUnlocked = true;
        if (animate) arrayAnimateCompleted = arrayMasterUnlocked = true;
        if (master) arrayMasterCompleted = true;
      case 'linkedlist':
        if (learn) linkedListLearnCompleted = linkedListAnimateUnlocked = true;
        if (animate) linkedListAnimateCompleted = linkedListMasterUnlocked = true;
        if (master) linkedListMasterCompleted = true;
      case 'stack':
        if (learn) stackLearnCompleted = stackAnimateUnlocked = true;
        if (animate) stackAnimateCompleted = stackMasterUnlocked = true;
        if (master) stackMasterCompleted = true;
      case 'queue':
        if (learn) queueLearnCompleted = queueAnimateUnlocked = true;
        if (animate) queueAnimateCompleted = queueMasterUnlocked = true;
        if (master) queueMasterCompleted = true;
      case 'tree':
        if (learn) treeLearnCompleted = treeAnimateUnlocked = true;
        if (animate) treeAnimateCompleted = treeMasterUnlocked = true;
        if (master) treeMasterCompleted = true;
      case 'graph':
        if (learn) graphLearnCompleted = graphAnimateUnlocked = true;
        if (animate) graphAnimateCompleted = graphMasterUnlocked = true;
        if (master) graphMasterCompleted = true;
    }
  }

  static Future<void> _save() async {
    final id = _owner;
    if (id == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(id), jsonEncode(snapshot()));
    } catch (_) {
      // could not save – progress still counts for this session
    }
  }
}
