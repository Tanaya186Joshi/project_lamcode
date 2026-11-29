import 'package:flutter/material.dart';

import '../widgets/lam_puppet.dart';
import '../widgets/mr_lam.dart';

/// Route name given to every topic building (and the array map) so the
/// learn / animate / master screens can return to it.
const String kTopicBuildingRoute = 'topic-building';

/// Opens a topic building (or the array map) so [popToBuilding] can find it.
Future<T?> pushTopicBuilding<T>(BuildContext context, WidgetBuilder builder) {
  return Navigator.push<T>(
    context,
    MaterialPageRoute(
      builder: builder,
      settings: const RouteSettings(name: kTopicBuildingRoute),
    ),
  );
}

/// Called when a learn / animate / master floor is finished.
///
/// Goes back to the building the student came from instead of stacking a new
/// copy of it on top (which made the back button go to an old building, or –
/// for arrays – left a building with no way back at all). The building
/// refreshes itself when the floor's route closes, so the new unlocks show.
void popToBuilding(BuildContext context) {
  Navigator.of(context).popUntil(
    (route) => route.settings.name == kTopicBuildingRoute || route.isFirst,
  );
  // a line queued for the next screen (MrLam.queued) is said straight away
  final queued = MrLam.queued;
  if (queued != null) {
    MrLam.queued = null;
    final text = MrLam.lineFor(queued);
    if (text != null) LamPuppet.say(text);
  }
}
