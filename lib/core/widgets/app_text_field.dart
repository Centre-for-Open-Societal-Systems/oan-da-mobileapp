import 'package:flutter/material.dart';

import '../theme/app_field_style.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

/// Labeled text field used on forms such as Edit Profile.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.keyboardType,
    this.textInputAction,
    this.errorText,
    this.hint,
    this.obscureText = false,
    this.prefixLabel,
    this.suffixIcon,
    this.onSuffix,
    this.maxLines = 1,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? errorText;
  final String? hint;
  final bool obscureText;

  /// Short text inside the field, such as a country code.
  final String? prefixLabel;
  final IconData? suffixIcon;
  final VoidCallback? onSuffix;
  final int maxLines;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? _) {
            final bool filled = AppFieldStyle.hasText(controller.text);
            return TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              obscureText: obscureText,
              readOnly: readOnly,
              maxLines: maxLines,
              minLines: maxLines > 1 ? maxLines : null,
              style: AppFieldStyle.textStyle(filled, fontSize: 16),
              decoration: AppFieldStyle.decoration(
                filled: filled,
                hintText: hint,
                errorText: errorText,
                prefixIcon: _prefix(filled),
                prefixIconConstraints: BoxConstraints(
                  minWidth: prefixLabel == null ? 44 : 96,
                  minHeight: 48,
                ),
                suffixIcon: suffixIcon == null
                    ? null
                    : GestureDetector(
                        onTap: onSuffix,
                        behavior: HitTestBehavior.opaque,
                        child: Icon(
                          suffixIcon,
                          color: AppFieldStyle.caret,
                          size: 20,
                        ),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget? _prefix(bool filled) {
    if (prefixLabel == null) {
      if (icon == null) {
        return null;
      }
      return Icon(icon, color: AppFieldStyle.ink(filled), size: 20);
    }
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            prefixLabel!,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontFamilyFallback: AppTheme.fontFamilyFallback,
              color: AppFieldStyle.ink(filled),
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
