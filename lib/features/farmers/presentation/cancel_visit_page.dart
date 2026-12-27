import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';

/// Reason captured before a farmer visit is marked cancelled.
class CancelVisitPage extends ConsumerStatefulWidget {
  const CancelVisitPage({required this.visitId, super.key});

  final String visitId;

  @override
  ConsumerState<CancelVisitPage> createState() => _CancelVisitPageState();
}

class _CancelVisitPageState extends ConsumerState<CancelVisitPage> {
  String _reason = '';
  bool _sending = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reason.isEmpty) {
      _reason = AppLocalizations.of(context).rescheduleReasonValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.cancelVisitTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('cancel-visit-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          '${l10n.cancelReason.toUpperCase()}*',
                          style: AppText.meta,
                        ),
                        const SizedBox(height: 8),
                        _ReasonField(
                          value: _reason,
                          onTap: () => _pick(<String>[
                            l10n.rescheduleReasonValue,
                            l10n.farmersMissed,
                          ]),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.cancelRequired,
                          style: AppText.listSubtitle.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.cancelStays,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppTone.ink,
                          ),
                        ),
                        if (_error != null) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              color: AppColors.priceDown,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _RedButton(
                                label: l10n.cancelKeep,
                                filled: false,
                                onPressed: _sending
                                    ? () {}
                                    : () => Navigator.of(context).pop(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _RedButton(
                                label: l10n.cancelVisitAction,
                                onPressed: _sending
                                    ? () {}
                                    : () => _cancel(l10n),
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

  Future<void> _cancel(AppLocalizations l10n) async {
    final String reason = _reason.trim();
    if (widget.visitId.isEmpty || reason.isEmpty) {
      setState(() => _error = l10n.cancelRequired);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .cancelVisit(widget.visitId, reason: reason);
      if (!mounted) {
        return;
      }
      final String status = '${result.json?['status'] ?? ''}'.toLowerCase();
      final bool accepted = result.ok && status != 'error';
      if (!accepted) {
        setState(() {
          _sending = false;
          _error = result.message ?? l10n.cancelRequired;
        });
        return;
      }
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _sending = false;
        _error = l10n.cancelRequired;
      });
    }
  }

  Future<void> _pick(List<String> options) async {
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
      setState(() => _reason = picked);
    }
  }
}

class _ReasonField extends StatelessWidget {
  const _ReasonField({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: value,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppFieldStyle.fill(value.trim().isNotEmpty),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
    );
  }
}

class _RedButton extends StatelessWidget {
  const _RedButton({
    required this.label,
    required this.onPressed,
    this.filled = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color background = filled ? AppColors.priceDown : AppColors.surface;
    final Color foreground = filled ? AppColors.onFilled : AppColors.priceDown;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            border: Border.all(color: AppColors.priceDown),
          ),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ).copyWith(color: foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
