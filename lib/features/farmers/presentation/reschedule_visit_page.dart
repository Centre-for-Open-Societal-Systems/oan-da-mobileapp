import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';

const String _notifyId = 'e82205bb-d7c8-4039-9fda-39e4d68be35f';

const List<String> _liveReasons = <String>[
  'Farmer unavailable',
  'Weather / road access',
  'Agent schedule conflict',
  'Inputs not yet delivered',
  'Other',
];

/// New date and reason for a farmer visit.
class RescheduleVisitPage extends ConsumerStatefulWidget {
  const RescheduleVisitPage({
    super.key,
    required this.name,
    required this.farmerId,
    this.visitName = '',
    this.live = false,
  });

  final String name;
  final String farmerId;

  /// Registry visit id. Set when Confirm should post the reschedule.
  final String visitName;

  final bool live;

  @override
  ConsumerState<RescheduleVisitPage> createState() =>
      _RescheduleVisitPageState();
}

class _RescheduleVisitPageState extends ConsumerState<RescheduleVisitPage> {
  DateTime _date = DateTime.now();
  String _time = '09:00AM';
  String _reason = '';
  bool _saving = false;
  String _error = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reason.isEmpty && !widget.live) {
      _reason = AppLocalizations.of(context).rescheduleReasonValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String initials = _initials(widget.name);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.rescheduleVisit, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('reschedule-visit-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            DecoratedBox(
                              decoration: const BoxDecoration(
                                color: AppColors.creditFill,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: 40,
                                child: Center(
                                  child: Text(
                                    initials,
                                    style: AppText.listTitle.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    widget.name,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    widget.farmerId,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _DropField(
                          label: l10n.rescheduleDate,
                          value: _slashDate(_date),
                          filled: true,
                          onTap: _pickDate,
                        ),
                        const SizedBox(height: 12),
                        _DropField(
                          label: l10n.rescheduleTime,
                          value: _time,
                          filled: _time.trim().isNotEmpty,
                          onTap: () => _pick(const <String>[
                            '08:00AM',
                            '09:00AM',
                            '10:00AM',
                            '11:00AM',
                            '02:00PM',
                            '04:00PM',
                            '04:30PM',
                          ], (String value) => _time = value),
                        ),
                        const SizedBox(height: 12),
                        _DropField(
                          label: l10n.rescheduleReason,
                          value: _reason.isEmpty
                              ? l10n.rescheduleSelect
                              : _reason,
                          filled: _reason.isNotEmpty,
                          onTap: () => _pick(
                            widget.live
                                ? _liveReasons
                                : <String>[
                                    l10n.rescheduleReasonValue,
                                    l10n.farmersMissed,
                                    l10n.planPriorityMedium,
                                  ],
                            (String value) => _reason = value,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.rescheduleNotice(_notifyId),
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                        if (_error.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            _error,
                            style: AppText.listSubtitle.copyWith(
                              color: AppColors.priceDown,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.planCancel,
                                filled: false,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.rescheduleConfirm,
                                onPressed: _confirm,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm() async {
    if (!widget.live || widget.visitName.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    if (_saving || _reason.isEmpty) {
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .rescheduleVisit(widget.visitName, <String, Object?>{
            'scheduled_date': _iso(_date),
            'scheduled_time': _apiClock(_time),
            'reason': _reason,
          });
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(() {
          _saving = false;
          _error = result.message ?? '';
        });
        return;
      }
      final String message = result.message ?? '';
      if (message.isNotEmpty) {
        await openAppSuccessPage(context, title: message);
        if (!mounted) {
          return;
        }
      }
      Navigator.of(context).pop(message);
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pick(List<String> options, ValueChanged<String> apply) async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final String option in options)
                ListTile(
                  title: Text(option),
                  onTap: () => Navigator.of(context).pop(option),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => apply(picked));
    }
  }
}

class _DropField extends StatelessWidget {
  const _DropField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.filled,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final String title = '${label.toUpperCase()}*';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: AppText.meta),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: '$title $value',
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppFieldStyle.fill(filled),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        value,
                        style: AppText.listTitle.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(Icons.expand_more, color: AppColors.body),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _initials(String name) {
  final List<String> parts = name
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .take(2)
      .toList();
  return parts.map((String part) => part[0].toUpperCase()).join();
}

String _iso(DateTime day) {
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

String _apiClock(String clock) {
  final RegExpMatch? match = RegExp(
    r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
    caseSensitive: false,
  ).firstMatch(clock.trim());
  if (match == null) {
    return clock;
  }
  var hour = int.parse(match.group(1)!);
  final String minute = match.group(2)!;
  final String suffix = match.group(3)!.toUpperCase();
  if (suffix == 'PM' && hour < 12) {
    hour += 12;
  }
  if (suffix == 'AM' && hour == 12) {
    hour = 0;
  }
  return '${hour.toString().padLeft(2, '0')}:$minute';
}

String _slashDate(DateTime day) {
  final String date = day.day.toString().padLeft(2, '0');
  final String month = day.month.toString().padLeft(2, '0');
  return '$date/$month/${day.year}';
}
