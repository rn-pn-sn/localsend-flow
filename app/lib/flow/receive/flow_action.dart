import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/flow_action_open.dart';
import 'package:localsend_app/util/ui/snackbar.dart';
import 'package:logging/logging.dart';
import 'package:routerino/routerino.dart';

final _logger = Logger('FlowAction');

class _PendingFlowAction {
  final String sessionId;
  final String action;
  final bool passReceivedFile;

  const _PendingFlowAction(this.sessionId, this.action, this.passReceivedFile);
}

/// An action that is due to run, and whether it should receive the saved files.
typedef FlowActionRun = ({String action, bool passReceivedFile});

/// Non-empty paths of files this session saved, in session order.
/// A gallery save has no path and is left out.
List<String> flowSavedFilePaths(Iterable<String?> paths) {
  return [
    for (final path in paths)
      if (path != null && path.isNotEmpty) path,
  ];
}

_PendingFlowAction? _pending;
bool _openFailed = false;

/// Whether the latest [runPendingFlowAction] had an action that did not open.
/// Reading it clears the flag.
bool consumeFlowActionOpenFailed() {
  final failed = _openFailed;
  _openFailed = false;
  return failed;
}

/// The action to run when [sessionId] finishes without errors, or null.
///
/// A message never runs one. A different session never runs one. A blank action is none.
/// [pendingPassReceivedFile] is kept with the action and is ignored when no action is due.
FlowActionRun? flowActionToRun({
  required bool hasError,
  required bool isMessage,
  required String sessionId,
  required String? pendingSessionId,
  required String? pendingAction,
  bool pendingPassReceivedFile = false,
}) {
  if (hasError || isMessage || pendingSessionId != sessionId) {
    return null;
  }
  final action = favoriteFlowAction(pendingAction);
  if (action == null) {
    return null;
  }
  return (action: action, passReceivedFile: pendingPassReceivedFile);
}

/// Remembers [action] for [sessionId]. A blank action clears it.
/// A failed finish leaves the memory in place, so a later success of the same session still runs.
/// [passReceivedFile] is stored only together with an action.
void rememberReceiveFlowAction({required String? sessionId, required String? action, bool passReceivedFile = false}) {
  if (sessionId == null) {
    return;
  }
  final value = favoriteFlowAction(action);
  if (value == null) {
    if (_pending?.sessionId == sessionId) {
      _pending = null;
    }
    return;
  }
  _pending = _PendingFlowAction(sessionId, value, passReceivedFile);
}

/// The action for a finished session, consumed only when one is actually due.
FlowActionRun? takeFlowActionToRun({required bool hasError, required bool isMessage, required String sessionId}) {
  final pending = _pending;
  final run = flowActionToRun(
    hasError: hasError,
    isMessage: isMessage,
    sessionId: sessionId,
    pendingSessionId: pending?.sessionId,
    pendingAction: pending?.action,
    pendingPassReceivedFile: pending?.passReceivedFile ?? false,
  );
  if (run != null) {
    _pending = null;
  }
  return run;
}

/// Drops a remembered action. Tests use this so cases do not share memory.
void resetPendingFlowAction() {
  _pending = null;
  _openFailed = false;
}

/// Opens the action chosen for [sessionId].
///
/// Returns true when this session had an action, including when the target could not be opened.
/// The caller then skips the dialog that would open the received file.
/// [savedPaths] are handed over only when the flow asked to pass the received file.
Future<bool> runPendingFlowAction({
  required String sessionId,
  required bool hasError,
  required bool isMessage,
  List<String> savedPaths = const [],
}) async {
  _openFailed = false;
  final run = takeFlowActionToRun(hasError: hasError, isMessage: isMessage, sessionId: sessionId);
  if (run == null) {
    return false;
  }
  final opened = await openFlowAction(run.action, run.passReceivedFile ? savedPaths : const []);
  _openFailed = !opened;
  if (!opened) {
    _logger.warning('Could not run flow action ${run.action}');
    try {
      // ignore: use_build_context_synchronously
      Routerino.context.showSnackBar(flowLabels.actionFailed);
    } catch (e, st) {
      _logger.warning('Could not show the flow action error', e, st);
    }
  }
  return true;
}
