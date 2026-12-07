import 'package:flutter/material.dart';

import '../theme/app_field_style.dart';
import '../theme/app_text.dart';

/// Tappable form row that opens a picker. Shares the label style of
/// [AppTextField].
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.hint,
    this.icon,
    this.trailing,
    this.onTap,
    this.value,
  });

  final String label;
  final IconData? icon;
  final IconData? trailing;
  final String hint;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool filled = AppFieldStyle.hasText(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        Semantics(
          button: onTap != null,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: DecoratedBox(
              decoration: AppFieldStyle.box(filled),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      if (icon != null) ...<Widget>[
                        Icon(icon, color: AppFieldStyle.ink(filled), size: 20),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          filled ? value! : hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFieldStyle.textStyle(filled, fontSize: 16),
                        ),
                      ),
                      if (trailing != null)
                        Icon(trailing, color: AppFieldStyle.caret, size: 22),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
