import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../domain/crop_geo.dart';

/// Label row used above crop-sown and livestock fields.
class ReportFieldLabel extends StatelessWidget {
  const ReportFieldLabel({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
    this.auto = false,
  });

  final String label;
  final Widget child;
  final bool required;
  final bool auto;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(
              child: Text(
                label,
                style: AppText.listTitle.copyWith(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (required)
              Text(
                ' *',
                style: AppText.listTitle.copyWith(
                  color: AppColors.priceDown,
                  fontSize: 16,
                ),
              ),
            if (auto) ...<Widget>[
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.creditFill,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    l10n.cropAutoFilled,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

/// Rounded text box shared by crop-sown and livestock forms.
class ReportFieldBox extends StatelessWidget {
  const ReportFieldBox({
    super.key,
    this.text = '',
    this.hint = '',
    this.controller,
    this.menu = false,
    this.icon,
    this.iconAtEnd = false,
    this.muted = false,
    this.onTap,
    this.keyboardType,
    this.onChanged,
    this.autofilled = false,
    this.readOnly = false,
    this.disabled = false,
    this.onClear,
  });

  final String text;
  final String hint;
  final TextEditingController? controller;
  final bool menu;
  final IconData? icon;
  final bool iconAtEnd;
  final bool muted;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final bool autofilled;
  final bool readOnly;

  /// Grey box for a value the form fills and the user cannot change.
  final bool disabled;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    if (controller == null) {
      return _shell(context, AppFieldStyle.hasText(text), text);
    }
    return ListenableBuilder(
      listenable: controller!,
      builder: (BuildContext context, Widget? _) {
        return _shell(context, AppFieldStyle.hasText(controller!.text), text);
      },
    );
  }

  Widget _shell(BuildContext context, bool filled, String shown) {
    final Widget field = DecoratedBox(
      decoration: disabled
          ? AppFieldStyle.box(false)
                .copyWith(color: AppTone.isDark ? null : AppColors.disabledFill)
          : AppFieldStyle.box(filled || (autofilled && filled)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              if (icon != null && !iconAtEnd) ...<Widget>[
                Icon(icon, size: 18, color: AppFieldStyle.ink(filled)),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: controller == null
                    ? Text(
                        filled ? shown : hint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppFieldStyle.textStyle(filled),
                      )
                    : TextField(
                        controller: controller,
                        readOnly: readOnly || onTap != null,
                        keyboardType: keyboardType,
                        onChanged: onChanged,
                        decoration: InputDecoration(
                          isCollapsed: true,
                          filled: false,
                          constraints: const BoxConstraints(),
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          hintText: hint,
                          hintStyle: AppFieldStyle.textStyle(false),
                        ),
                        style: AppFieldStyle.textStyle(filled),
                      ),
              ),
              if (icon != null && iconAtEnd) ...<Widget>[
                const SizedBox(width: 10),
                Icon(icon, size: 18, color: AppFieldStyle.ink(filled)),
              ],
              if (onClear != null && filled)
                Semantics(
                  button: true,
                  label: MaterialLocalizations.of(context).deleteButtonTooltip,
                  child: GestureDetector(
                    onTap: onClear,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        Icons.close,
                        color: AppFieldStyle.ink(false),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              if (menu)
                Icon(
                  Icons.keyboard_arrow_down,
                  color: AppFieldStyle.caret,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
    if (onTap == null) {
      return field;
    }
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: controller == null ? field : AbsorbPointer(child: field),
    );
  }
}

/// Inline dropdown used by crop-sown geo and livestock selects.
class ReportMenuField extends StatelessWidget {
  const ReportMenuField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.open,
    required this.options,
    required this.selectedId,
    required this.onOpen,
    required this.onSelect,
    this.required = false,
    this.auto = false,
    this.highlight = false,
  });

  final String label;
  final String hint;
  final bool required;
  final bool auto;
  final bool highlight;
  final String value;
  final bool open;
  final List<CropGeoValue> options;
  final String selectedId;
  final VoidCallback onOpen;
  final Future<void> Function(String id) onSelect;

  @override
  Widget build(BuildContext context) {
    return ReportFieldLabel(
      label: label,
      required: required,
      auto: auto,
      child: AppSelectMenu(
        label: '',
        hint: hint,
        value: value,
        open: open,
        emphasized: highlight,
        panelHint: hint,
        options: <AppSelectOption>[
          for (final CropGeoValue option in options)
            AppSelectOption(id: option.id, label: option.name),
        ],
        selectedId: selectedId,
        onOpen: onOpen,
        onSelect: (String id) {
          onSelect(id);
        },
      ),
    );
  }
}

/// Save Draft, Previous Step, and Save & Next bar shared by the survey forms.
class ReportStepFooter extends StatelessWidget {
  const ReportStepFooter({
    super.key,
    required this.onPrevious,
    required this.onNext,
    this.onSaveDraft,
    this.nextLabel,
    this.stacked = false,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onSaveDraft;
  final String? nextLabel;

  /// Puts the next button on its own line, for a label too long to share one.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget previous = _StepButton(
      label: l10n.cropPreviousStep,
      foreground: AppTone.muted,
      leading: Icons.arrow_back,
      expand: true,
      onPressed: onPrevious,
    );
    final Widget next = _StepButton(
      label: nextLabel ?? l10n.cropSaveNext,
      foreground: AppColors.onFilled,
      background: AppColors.primary,
      trailing: Icons.arrow_forward,
      expand: true,
      filled: true,
      onPressed: onNext,
    );
    return ColoredBox(
      color: pageBackground(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _StepButton(
                      label: l10n.cropSaveDraft,
                      foreground: AppTone.ink,
                      onPressed: onSaveDraft ?? () {},
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.check, size: 18, color: AppTone.muted),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.cropAutoSaved,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listSubtitle.copyWith(
                          color: AppTone.muted,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (stacked) ...<Widget>[
                  next,
                  const SizedBox(height: 12),
                  previous,
                ] else
                  Row(
                    children: <Widget>[
                      Expanded(flex: 5, child: previous),
                      const SizedBox(width: 12),
                      Expanded(flex: 6, child: next),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.foreground,
    required this.onPressed,
    this.background,
    this.leading,
    this.trailing,
    this.expand = false,
    this.filled = false,
  });

  final String label;
  final Color foreground;
  final Color? background;
  final IconData? leading;
  final IconData? trailing;
  final VoidCallback? onPressed;
  final bool expand;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    final Color fill = !enabled && filled
        ? AppColors.disabledFill
        : (background ?? AppTone.card);
    final Color ink = !enabled && filled ? AppColors.textPrimary : foreground;
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: filled ? null : Border.all(color: AppColors.buttonBorder),
          boxShadow: filled && enabled
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: SizedBox(
          height: 48,
          width: expand ? double.infinity : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  Icon(leading, size: 18, color: ink),
                  const SizedBox(width: 8),
                ],
                if (expand)
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppText.listTitle.copyWith(
                        color: ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  Text(
                    label,
                    maxLines: 1,
                    style: AppText.listTitle.copyWith(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: 8),
                  Icon(trailing, size: 18, color: ink),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
