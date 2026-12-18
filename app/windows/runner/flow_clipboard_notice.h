#ifndef RUNNER_FLOW_CLIPBOARD_NOTICE_H_
#define RUNNER_FLOW_CLIPBOARD_NOTICE_H_

namespace flutter {
class BinaryMessenger;
}

// [FLOW] A notice that does not activate the app and does not enter the notification center.
void RegisterFlowClipboardNotice(flutter::BinaryMessenger* messenger);
void ResetFlowClipboardNotice();

#endif  // RUNNER_FLOW_CLIPBOARD_NOTICE_H_
