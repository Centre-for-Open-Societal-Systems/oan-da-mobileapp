import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';

/// Opens the gathering record. The list row only has the title and id.
Future<void> showGatheringDetail(
  BuildContext context, {
  required String name,
  required String title,
}) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return GatheringDetailDialog(name: name, title: title);
    },
  );
}

class GatheringDetailDialog extends ConsumerStatefulWidget {
  const GatheringDetailDialog({
    super.key,
    required this.name,
    required this.title,
  });

  final String name;
  final String title;

  @override
  ConsumerState<GatheringDetailDialog> createState() =>
      _GatheringDetailDialogState();
}

class _GatheringDetailDialogState extends ConsumerState<GatheringDetailDialog> {
  GatheringDetail? _detail;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      setState(() => _failed = true);
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _failed = true);
      }
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .gathering(widget.name);
      if (!mounted) {
        return;
      }
      final GatheringDetail? detail = result.ok
          ? gatheringDetailFromResponse(result.json)
          : null;
      setState(() {
        _detail = detail;
        _failed = detail == null;
      });
    } on Object {
      if (mounted) {
        setState(() => _failed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GatheringDetail? detail = _detail;
    final String title = detail == null || detail.label.isEmpty
        ? widget.title
        : detail.label;
    final String name = detail == null || detail.name.isEmpty
        ? widget.name
        : detail.name;
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: AppText.listTitle.copyWith(fontSize: 20),
                        ),
                        if (name.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            name,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _CloseMark(onTap: () => Navigator.of(context).pop()),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.buttonBorder),
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: detail == null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: _failed
                              ? Text(
                                  l10n.gatheringDetailFailed,
                                  textAlign: TextAlign.center,
                                  style: AppText.listSubtitle.copyWith(
                                    fontSize: 14,
                                  ),
                                )
                              : const CircularProgressIndicator(),
                        ),
                      )
                    : _DetailBody(detail: detail, l10n: l10n),
              ),
            ),
            const Divider(height: 1, color: AppColors.buttonBorder),
            ColoredBox(
              color: const Color(0xFFF7F6F3),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    _DialogButton(
                      label: l10n.close,
                      filled: false,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 10),
                    _DialogButton(
                      label: l10n.gatheringMarkCompleted,
                      filled: true,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail, required this.l10n});

  final GatheringDetail detail;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _Fact(
                label: l10n.gatheringTime,
                value: gatheringWhenLabel(detail.scheduledAt),
              ),
            ),
            Expanded(
              child: _Fact(label: l10n.gatheringVenue, value: detail.venue),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.gatheringStatus,
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  if (detail.status.isNotEmpty)
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          detail.status,
                          style: AppText.listTitle.copyWith(
                            color: const Color(0xFF2563EB),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.gatheringAttendees(detail.attendees.length),
          style: AppText.listTitle.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 10),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Column(
            children: <Widget>[
              for (
                var index = 0;
                index < detail.attendees.length;
                index++
              ) ...<Widget>[
                if (index > 0)
                  const Divider(height: 1, color: AppColors.buttonBorder),
                _AttendeeRow(attendee: detail.attendees[index], l10n: l10n),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppText.listSubtitle.copyWith(fontSize: 13)),
        const SizedBox(height: 4),
        Text(value, style: AppText.listTitle.copyWith(fontSize: 15)),
      ],
    );
  }
}

class _AttendeeRow extends StatelessWidget {
  const _AttendeeRow({required this.attendee, required this.l10n});

  final GatheringAttendee attendee;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      attendee.farmerId,
      attendee.phone,
    ].where((String part) => part.isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  attendee.name,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                if (meta.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          if (attendee.smsStatus.isNotEmpty) ...<Widget>[
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                border: Border.all(color: AppColors.buttonBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  l10n.gatheringSmsStatus(attendee.smsStatus),
                  style: AppText.listSubtitle.copyWith(fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CloseMark extends StatelessWidget {
  const _CloseMark({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).close,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Icons.close, size: 18, color: AppColors.body),
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            border: filled ? null : Border.all(color: AppColors.buttonBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              label,
              style: AppText.listTitle.copyWith(
                fontSize: 14,
                color: filled ? AppColors.onFilled : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `30 Nov, 09:00` from the gathering's scheduled time.
String gatheringWhenLabel(DateTime? at) {
  if (at == null) {
    return '';
  }
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final String hour = at.hour.toString().padLeft(2, '0');
  final String minute = at.minute.toString().padLeft(2, '0');
  return '${at.day} ${months[at.month - 1]}, $hour:$minute';
}
