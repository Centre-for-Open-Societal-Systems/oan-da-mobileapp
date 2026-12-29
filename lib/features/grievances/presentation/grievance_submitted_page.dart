import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../visits/presentation/visit_widgets.dart';
import '../data/grievance_web_rules.dart';

/// Result of a raised grievance: sent to the Grievance Service, or queued for
/// it. A sensitive grievance also shows its status PIN here and nowhere else.
class GrievanceSubmittedPage extends StatelessWidget {
  const GrievanceSubmittedPage({super.key, required this.receipt});

  final GrievanceReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String reference = receipt.ticket.isNotEmpty
        ? receipt.ticket
        : receipt.queueReference.isNotEmpty
        ? receipt.queueReference
        : l10n.grievanceQueuedReference;
    return Scaffold(
      backgroundColor: AppTone.isDark
          ? pageBackground(context)
          : AppColors.successCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: AppColors.surface,
                          child: Icon(
                            receipt.pending ? Icons.schedule : Icons.check,
                            color: receipt.pending
                                ? AppColors.warningAction
                                : AppColors.visitGreen,
                            size: 36,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          receipt.pending
                              ? l10n.grievanceQueuedTitle
                              : l10n.grievanceSubmitSuccessTitle,
                          textAlign: TextAlign.center,
                          style: AppText.listTitle.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 8),
                        _line(
                          receipt.pending
                              ? l10n.grievanceQueuedBody(
                                  receipt.message.isNotEmpty
                                      ? receipt.message
                                      : l10n.grievanceQueuedReason,
                                )
                              : receipt.ticket.isEmpty
                              ? l10n.grievanceSubmittedOk
                              : l10n.grievanceSubmitSuccessBody(receipt.ticket),
                        ),
                        if (receipt.statusPin.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 18),
                          _StatusPin(receipt.statusPin),
                        ],
                        const SizedBox(height: 14),
                        _line(l10n.grievanceReference(reference)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: VisitActionButton(
                  label: l10n.doneAction,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AppText.listSubtitle.copyWith(
        fontSize: 14,
        height: 1.4,
        color: AppTone.ink,
      ),
    );
  }
}

class _StatusPin extends StatelessWidget {
  const _StatusPin(this.pin);

  final String pin;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.key_outlined, color: AppTone.link, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.grievancePinTitle,
                    style: AppText.listTitle.copyWith(
                      fontSize: 14,
                      color: AppTone.link,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              pin,
              semanticsLabel: l10n.grievancePinLabel(pin.split('').join(' ')),
              textAlign: TextAlign.center,
              style: AppText.welcome.copyWith(fontSize: 32, letterSpacing: 8),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.grievancePinHint,
              textAlign: TextAlign.center,
              style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
