import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../da/data/da_services.dart';

String summarySpanHeading(AppLocalizations l10n, SummarySpan span) {
  return switch (span) {
    SummarySpan.last7 => l10n.summaryLast7,
    SummarySpan.last30 => l10n.summaryLast30,
    SummarySpan.last90 => l10n.summaryLast90,
    SummarySpan.quarter => l10n.summaryThisQuarter,
    SummarySpan.year => l10n.summaryThisYear,
  };
}

String summarySpanLabel(AppLocalizations l10n, SummarySpan span) {
  return switch (span) {
    SummarySpan.last7 => l10n.summaryRange7,
    SummarySpan.last30 => l10n.summaryRange30,
    SummarySpan.last90 => l10n.summaryRange90,
    SummarySpan.quarter => l10n.summaryRangeQuarter,
    SummarySpan.year => l10n.summaryRangeYear,
  };
}

/// Radio list for the summary window. Returns the span when Apply is tapped.
Future<SummarySpan?> showSummaryRangeDialog(
  BuildContext context,
  SummarySpan selected,
) {
  return showDialog<SummarySpan>(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: AppColors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: _SummaryRangeCard(selected: selected),
      );
    },
  );
}

class _SummaryRangeCard extends StatefulWidget {
  const _SummaryRangeCard({required this.selected});

  final SummarySpan selected;

  @override
  State<_SummaryRangeCard> createState() => _SummaryRangeCardState();
}

class _SummaryRangeCardState extends State<_SummaryRangeCard> {
  late SummarySpan _selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const List<SummarySpan> spans = SummarySpan.values;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int index = 0; index < spans.length; index++) ...<Widget>[
            _RangeRow(
              label: summarySpanLabel(l10n, spans[index]),
              selected: spans[index] == _selected,
              onTap: () => setState(() => _selected = spans[index]),
            ),
            if (index != spans.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.buttonBorder,
              ),
          ],
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AppButton(
              label: l10n.summaryApply,
              onPressed: () => Navigator.of(context).pop(_selected),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeRow extends StatelessWidget {
  const _RangeRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = selected ? AppColors.primary : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            children: <Widget>[
              _RadioMark(selected: selected),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontFamilyFallback: AppTheme.fontFamilyFallback,
                    color: ink,
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.toggleOff,
          width: 2,
        ),
      ),
      child: SizedBox.square(
        dimension: 22,
        child: selected
            ? Center(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 10),
                ),
              )
            : null,
      ),
    );
  }
}
