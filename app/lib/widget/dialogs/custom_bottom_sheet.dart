import 'package:flutter/material.dart';
import 'package:localsend_app/flow/theme/local_flow_theme.dart';
import 'package:routerino/routerino.dart';

class CustomBottomSheet extends StatelessWidget {
  final String title;
  final String? description;
  final Widget child;
  const CustomBottomSheet({
    required this.title,
    required this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // [FLOW] A transparent scaffold must not leave the sheet as a hole.
    return RouterinoBottomSheet(
      title: title,
      description: description,
      backgroundColor: localFlowPageCover(Theme.of(context)),
      borderRadius: 20,
      child: child,
    );
  }
}
