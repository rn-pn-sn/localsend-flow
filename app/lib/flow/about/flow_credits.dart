import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:localsend_app/flow/about/flow_about_description.dart';
import 'package:localsend_app/flow/about/flow_about_labels.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:url_launcher/url_launcher.dart';

const flowCopyrightHolder = 'Tien Nam Do';

const flowSourceUrl = 'https://github.com/rn-pn-sn/localsend-flow';

const flowUpstreamSourceUrl = 'https://github.com/localsend/localsend';

final _personWithGithub = RegExp(r'(.+) \(@([\w\-_]+)\)');

class FlowCopyright extends StatelessWidget {
  const FlowCopyright({super.key});

  @override
  Widget build(BuildContext context) {
    return Text('© ${DateTime.now().year} $flowCopyrightHolder', textAlign: TextAlign.center);
  }
}

class FlowAboutIntro extends StatelessWidget {
  const FlowAboutIntro({required this.primaryColor});

  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    const heading = TextStyle(fontWeight: FontWeight.bold);
    final locale = TranslationProvider.of(context).locale;
    final labels = flowAboutLabelsFor(locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(flowAboutDescriptionFor(locale)),
        const SizedBox(height: 20),
        Text(labels.maintainer, style: heading),
        Text.rich(flowPersonSpan(label: 'STE1NER (@rn-pn-sn)', primaryColor: primaryColor)),
        const SizedBox(height: 20),
        Text(labels.author, style: heading),
        Text.rich(flowPersonSpan(label: 'Tien Nam Do (@Tienisto)', primaryColor: primaryColor)),
        const SizedBox(height: 20),
        Text(labels.contribution),
      ],
    );
  }
}

class FlowSourceCodeButtons extends StatelessWidget {
  const FlowSourceCodeButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () async {
            await launchUrl(Uri.parse(flowSourceUrl), mode: LaunchMode.externalApplication);
          },
          child: const Text('Source Code (LocalFlow)'),
        ),
        TextButton(
          onPressed: () async {
            await launchUrl(Uri.parse(flowUpstreamSourceUrl), mode: LaunchMode.externalApplication);
          },
          child: const Text('Source Code (LocalSend)'),
        ),
      ],
    );
  }
}

InlineSpan flowPersonSpan({required String label, required Color primaryColor}) {
  if (label.startsWith('@')) {
    return TextSpan(
      text: label,
      style: TextStyle(color: primaryColor),
      recognizer: TapGestureRecognizer()
        ..onTap = () async {
          await launchUrl(Uri.parse('https://github.com/${label.substring(1)}'), mode: LaunchMode.externalApplication);
        },
    );
  }

  final match = _personWithGithub.firstMatch(label);
  if (match == null) {
    return TextSpan(text: label);
  }

  final fullName = match.group(1)!;
  final githubName = match.group(2)!;
  return TextSpan(
    children: [
      TextSpan(text: fullName),
      const TextSpan(text: ' '),
      TextSpan(
        text: '@$githubName',
        style: TextStyle(color: primaryColor),
        recognizer: TapGestureRecognizer()
          ..onTap = () async {
            await launchUrl(Uri.parse('https://github.com/$githubName'), mode: LaunchMode.externalApplication);
          },
      ),
    ],
  );
}
