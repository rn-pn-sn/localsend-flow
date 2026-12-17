import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:localsend_app/flow/changelog.dart';
import 'package:localsend_app/provider/version_provider.dart';

/// Settings version line: `1.19.2 (f1)` from the highest `flow-N` of this upstream version.
class FlowVersionText extends StatefulWidget {
  final VersionData version;

  const FlowVersionText({super.key, required this.version});

  @override
  State<FlowVersionText> createState() => _FlowVersionTextState();
}

class _FlowVersionTextState extends State<FlowVersionText> {
  late final Future<String> _label = _load();

  Future<String> _load() async {
    try {
      final markdown = await rootBundle.loadString(flowChangelogAsset);
      return flowVersionLabel(widget.version.version, markdown, fallback: widget.version.combinedString);
    } catch (_) {
      return widget.version.combinedString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _label,
      builder: (context, snapshot) {
        return Text('Version: ${snapshot.data ?? widget.version.combinedString}', textAlign: TextAlign.center);
      },
    );
  }
}
