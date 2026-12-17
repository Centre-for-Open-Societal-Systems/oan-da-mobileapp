import 'package:flutter/material.dart';

/// Forces a 48×48 px hit target, including empty padding around a small icon.
class AccessibleTapTarget extends StatelessWidget {
  const AccessibleTapTarget({
    super.key,
    required this.onTap,
    required this.semanticLabel,
    required this.child,
    this.tooltip,
    this.selected = false,
  });

  static const double minExtent = 48;

  final VoidCallback? onTap;
  final String semanticLabel;
  final String? tooltip;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Widget target = Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            const SizedBox(width: minExtent, height: minExtent),
            ExcludeSemantics(child: child),
          ],
        ),
      ),
    );
    if (tooltip == null) {
      return target;
    }
    return Tooltip(message: tooltip!, child: target);
  }
}
