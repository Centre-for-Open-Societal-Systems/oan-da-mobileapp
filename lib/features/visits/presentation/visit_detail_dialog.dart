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

/// Loads one visit and shows its record.
Future<void> showVisitDetail(BuildContext context, {required String name}) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return VisitDetailDialog(name: name);
    },
  );
}

class VisitDetailDialog extends ConsumerStatefulWidget {
  const VisitDetailDialog({super.key, required this.name});

  final String name;

  @override
  ConsumerState<VisitDetailDialog> createState() => _VisitDetailDialogState();
}

class _VisitDetailDialogState extends ConsumerState<VisitDetailDialog> {
  DaVisitDetail? _detail;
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
          .visit(widget.name);
      if (!mounted) {
        return;
      }
      final DaVisitDetail? detail = result.ok
          ? visitFromResponse(result.json)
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
    final DaVisitDetail? detail = _detail;
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.visitDetailsTitle,
                      style: AppText.section.copyWith(fontSize: 18),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              if (detail == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: _failed
                        ? Text(
                            l10n.visitDetailFailed,
                            textAlign: TextAlign.center,
                            style: AppText.listSubtitle,
                          )
                        : const CircularProgressIndicator(),
                  ),
                )
              else ...<Widget>[
                _Line(label: l10n.visitsFarmer, value: detail.farmerId),
                _Line(label: l10n.visitPurpose, value: detail.purpose),
                _Line(
                  label: l10n.visitWhen,
                  value: detail.scheduledAt == null
                      ? l10n.visitsDash
                      : _visitClock(detail.scheduledAt!),
                ),
                _Line(
                  label: l10n.farmerProfileKebele,
                  value: detail.kebele.isEmpty
                      ? l10n.visitsDash
                      : detail.kebele,
                ),
                _Line(
                  label: l10n.visitsStatus,
                  value: detail.uiStatus.isNotEmpty
                      ? detail.uiStatus
                      : detail.physicalStatus,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              textAlign: TextAlign.right,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

String _visitClock(DateTime at) {
  final String hour = at.hour.toString().padLeft(2, '0');
  final String minute = at.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
