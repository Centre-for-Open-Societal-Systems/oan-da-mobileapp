import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// One choice in a list. The selected row shows a check. The others keep a
/// 1 px border until they are pressed.
class OptionRow extends StatefulWidget {
  const OptionRow({
    super.key,
    required this.title,
    this.subtitle,
    this.selected = false,
    this.bordered = false,
    this.plain = false,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final bool bordered;

  /// No card fill. Saved and home rows sit on the page.
  final bool plain;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  State<OptionRow> createState() => _OptionRowState();
}

class _OptionRowState extends State<OptionRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool showBorder = widget.bordered && !widget.selected && !_pressed;
    return Semantics(
      button: widget.onTap != null,
      selected: widget.selected,
      label: widget.title,
      explicitChildNodes: widget.trailing != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _pressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _pressed = false),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _pressed
                ? AppColors.statusFill
                : widget.plain
                ? Colors.transparent
                : AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: showBorder
                ? Border.all(color: AppColors.buttonBorder)
                : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(widget.title, style: AppText.listTitle),
                        if (widget.subtitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(widget.subtitle!, style: AppText.listSubtitle),
                        ],
                      ],
                    ),
                  ),
                  if (widget.trailing != null)
                    widget.trailing!
                  else if (widget.selected)
                    const Icon(Icons.check, color: AppColors.primary, size: 22),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
