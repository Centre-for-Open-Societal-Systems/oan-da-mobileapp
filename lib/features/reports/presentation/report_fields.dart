import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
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

  @override
  Widget build(BuildContext context) {
    if (controller == null) {
      return _shell(AppFieldStyle.hasText(text), text);
    }
    return ListenableBuilder(
      listenable: controller!,
      builder: (BuildContext context, Widget? _) {
        return _shell(AppFieldStyle.hasText(controller!.text), text);
      },
    );
  }

  Widget _shell(bool filled, String shown) {
    final Widget field = DecoratedBox(
      decoration: AppFieldStyle.box(filled),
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
                        readOnly: onTap != null,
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

  Widget _menuList() {
    final Widget list = Column(
      children: <Widget>[
        if (hint.isNotEmpty)
          _ReportMenuOption(
            label: hint,
            selected: false,
            muted: true,
            onTap: () => onSelect(''),
          ),
        for (final CropGeoValue option in options)
          _ReportMenuOption(
            label: option.name,
            selected: option.id == selectedId,
            onTap: () => onSelect(option.id),
          ),
      ],
    );
    if (options.length <= 6) {
      return list;
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 280),
      child: SingleChildScrollView(child: list),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool filled = AppFieldStyle.hasText(value);
    return ReportFieldLabel(
      label: label,
      required: required,
      auto: auto,
      child: DecoratedBox(
        decoration: AppFieldStyle.box(filled).copyWith(
          border: Border.all(
            color: open || (highlight && filled)
                ? AppColors.visitGreen
                : AppFieldStyle.edge,
            width: open || (highlight && filled) ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: <Widget>[
            GestureDetector(
              onTap: onOpen,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          filled ? value : hint,
                          style: AppFieldStyle.textStyle(filled),
                        ),
                      ),
                      Icon(
                        open
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppFieldStyle.caret,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (open)
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.buttonBorder),
                  ),
                ),
                child: _menuList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReportMenuOption extends StatelessWidget {
  const _ReportMenuOption({
    required this.label,
    required this.selected,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final bool selected;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ColoredBox(
        color: selected ? AppColors.greenBackground : AppColors.surface,
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(
                color: selected
                    ? AppColors.primary
                    : muted
                    ? AppColors.body
                    : AppColors.textSecondary,
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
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
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                      onPressed: () {},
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
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: _StepButton(
                        label: l10n.cropPreviousStep,
                        foreground: AppTone.muted,
                        leading: Icons.arrow_back,
                        expand: true,
                        onPressed: onPrevious,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: _StepButton(
                        label: l10n.cropSaveNext,
                        foreground: AppColors.onFilled,
                        background: AppColors.primary,
                        trailing: Icons.arrow_forward,
                        expand: true,
                        filled: true,
                        onPressed: onNext,
                      ),
                    ),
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
