import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../data/farmer_detail_data.dart';

Color get _line => AppTone.isDark ? AppColors.hint : AppColors.buttonBorder;

/// Horizontally scrolling tab chips under the detail header.
class FarmerDetailTabs extends StatelessWidget {
  const FarmerDetailTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onTap,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < labels.length; i++)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                child: Semantics(
                  button: true,
                  selected: i == index,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i == index ? AppColors.primary : AppTone.card,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        border: Border.all(
                          color: i == index ? AppColors.primary : _line,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Text(
                          labels[i],
                          style: AppText.listTitle.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: i == index
                                ? AppColors.onFilled
                                : AppTone.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Section card: title, divider, and a tinted panel of label/value rows.
class FarmerDetailCard extends StatelessWidget {
  const FarmerDetailCard({
    super.key,
    required this.title,
    this.rows = const <DetailRow>[],
    this.note = '',
    this.badge = '',
    this.stacked = false,
    this.footer,
  });

  final String title;
  final List<DetailRow> rows;
  final String note;
  final String badge;

  /// Puts each value under its label, for long text.
  final bool stacked;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: Row(
              children: <Widget>[
                Expanded(child: Text(title, style: AppText.section)),
                if (badge.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 8),
                  Text(
                    badge,
                    style: AppText.listTitle.copyWith(
                      fontSize: 13,
                      color: AppTone.positive,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: _line),
          const SizedBox(height: 12),
          if (note.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, rows.isEmpty ? 6 : 12),
              child: Text(
                note,
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
            ),
          if (rows.isNotEmpty) _Panel(rows: rows, stacked: stacked),
          if (footer != null) ...<Widget>[const SizedBox(height: 12), footer!],
        ],
      ),
    );
  }
}

/// Empty or error message on a detail screen.
class FarmerDetailMessage extends StatelessWidget {
  const FarmerDetailMessage({
    super.key,
    required this.title,
    this.body = '',
    this.icon,
    this.onRetry,
  });

  final String title;
  final String body;
  final IconData? icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return _Frame(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: 36,
                color: onRetry == null ? AppColors.toggleOff : AppTone.negative,
              ),
              const SizedBox(height: 12),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: body.isEmpty && onRetry == null
                  ? AppText.listSubtitle.copyWith(fontSize: 14)
                  : AppText.listTitle,
            ),
            if (body.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: 16),
              AppButton.secondary(
                label: AppLocalizations.of(context).retry,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTone.card,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(color: _line),
        ),
        child: Padding(padding: const EdgeInsets.all(12), child: child),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.rows, this.stacked = false});

  final List<DetailRow> rows;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final String dash = AppLocalizations.of(context).farmerProfileDash;
    final TextStyle labelStyle = AppText.listSubtitle.copyWith(
      fontSize: 12,
      color: AppTone.isDark ? AppColors.darkMuted : AppColors.hint,
    );
    final TextStyle valueStyle = AppText.listTitle.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.35,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.isDark
            ? AppColors.primaryPressed
            : AppColors.greenBackground,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final DetailRow row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(row.label.toUpperCase(), style: labelStyle),
                          const SizedBox(height: 4),
                          Text(
                            row.value.isEmpty ? dash : row.value,
                            style: valueStyle,
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Text(
                                row.label.toUpperCase(),
                                style: labelStyle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              row.value.isEmpty ? dash : row.value,
                              textAlign: TextAlign.end,
                              style: valueStyle,
                            ),
                          ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Collapsible section holding one collapsible item per record.
class FarmerDetailRecords extends StatefulWidget {
  const FarmerDetailRecords({
    super.key,
    required this.title,
    required this.records,
  });

  final String title;
  final List<({String title, List<DetailRow> rows})> records;

  @override
  State<FarmerDetailRecords> createState() => _FarmerDetailRecordsState();
}

class _FarmerDetailRecordsState extends State<FarmerDetailRecords> {
  bool _open = true;
  final Set<int> _expanded = <int>{0};

  @override
  Widget build(BuildContext context) {
    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Toggle(
            open: _open,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: EdgeInsets.fromLTRB(10, 8, 6, _open ? 12 : 8),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(widget.title, style: AppText.section)),
                  const SizedBox(width: 8),
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    color: AppTone.muted,
                  ),
                ],
              ),
            ),
          ),
          if (_open) ...<Widget>[
            Divider(height: 1, thickness: 1, color: _line),
            const SizedBox(height: 12),
            for (int i = 0; i < widget.records.length; i++)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                child: _record(i),
              ),
          ],
        ],
      ),
    );
  }

  Widget _record(int index) {
    final bool open = _expanded.contains(index);
    final ({String title, List<DetailRow> rows}) record = widget.records[index];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Toggle(
            open: open,
            onTap: () => setState(() {
              if (!_expanded.remove(index)) {
                _expanded.add(index);
              }
            }),
            child: ColoredBox(
              color: !open
                  ? AppTone.card
                  : AppTone.isDark
                  ? AppColors.textSecondary
                  : AppColors.statusFill,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      open ? Icons.expand_more : Icons.chevron_right,
                      size: 20,
                      color: AppTone.muted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        record.title,
                        style: AppText.listTitle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: AppTone.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.all(8),
              child: _Panel(rows: record.rows),
            ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.open, required this.onTap, required this.child});

  final bool open;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      ),
    );
  }
}
