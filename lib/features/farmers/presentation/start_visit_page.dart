import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';
import '../../visits/presentation/visit_widgets.dart';

/// Check-in shown from Start on a farmer visit.
class StartVisitPage extends ConsumerStatefulWidget {
  const StartVisitPage({
    super.key,
    required this.farmerId,
    required this.visitName,
    required this.purpose,
    this.post = false,
  });

  final String farmerId;
  final String visitName;
  final String purpose;

  /// When set, Check in posts the start payload for this visit.
  final bool post;

  @override
  ConsumerState<StartVisitPage> createState() => _StartVisitPageState();
}

class _StartVisitPageState extends ConsumerState<StartVisitPage> {
  bool _present = true;
  bool _saving = false;
  String _error = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.visitsStart, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('start-visit-list'),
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
                            const Icon(
                              Icons.place_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.farmersStartTitle,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    l10n.farmersPlannedOn(widget.farmerId),
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.farmersStartBody,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppTone.ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                            border: Border.all(color: AppColors.buttonBorder),
                          ),
                          child: Column(
                            children: <Widget>[
                              _Fact(
                                label: l10n.farmersArrival,
                                value: l10n.farmersArrivalValue,
                              ),
                              _Fact(
                                label: l10n.farmersGps,
                                value: l10n.farmersGpsValue,
                              ),
                              _Fact(
                                label: l10n.farmersVisitLabel,
                                value: '${widget.visitName}\n${widget.purpose}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => setState(() => _present = !_present),
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                _present
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.farmersPresent(widget.farmerId),
                                  style: AppText.listSubtitle.copyWith(
                                    fontSize: 13,
                                    height: 1.35,
                                    color: AppTone.ink,
                                  ),
                                ),
                              ),
                            ],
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
                                label: l10n.farmersCheckIn,
                                onPressed: _checkIn,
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

  Future<void> _checkIn() async {
    if (!_present || _saving) {
      return;
    }
    if (!widget.post) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .startVisit(widget.visitName, <String, Object?>{
            'gps': <String, Object?>{'lat': 0.0, 'lng': 0.0, 'accuracy_m': 0},
            'farmer_present': true,
            'client_op_id': newClientOpId(),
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
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.buttonBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                label.toUpperCase(),
                style: AppText.listSubtitle.copyWith(fontSize: 12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
