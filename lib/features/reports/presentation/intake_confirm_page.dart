import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/farmer_profile_avatar.dart';

typedef IntakeSummaryRow = ({String label, String value});

/// Review of a crop sown or livestock survey before it is sent. Pops `true`
/// to submit; back and Cancel pop without submitting.
class IntakeConfirmPage extends StatelessWidget {
  const IntakeConfirmPage({
    super.key,
    required this.farmer,
    required this.title,
    required this.rows,
  });

  final RegistryFarmer farmer;
  final String title;
  final List<IntakeSummaryRow> rows;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color line = AppTone.isDark ? AppColors.hint : AppColors.buttonBorder;
    final Color panel = AppTone.isDark
        ? AppColors.primaryPressed
        : AppColors.greenBackground;
    void close(bool submit) {
      // A second tap during the closing animation must not pop the form.
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Navigator.of(context).pop(submit);
      }
    }

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: '',
            showReadScreen: false,
            onBack: () => close(false),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: line),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            FarmerProfileAvatar.of(farmer, size: 44),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    title,
                                    style: AppText.pageTitle.copyWith(
                                      fontSize: 20,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.cropSubmitIntro,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Divider(height: 1, thickness: 1, color: line),
                        const SizedBox(height: 12),
                        Text(
                          l10n.cropRequestSummary,
                          style: AppText.meta.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: Column(
                              children: <Widget>[
                                for (
                                  int i = 0;
                                  i < rows.length;
                                  i++
                                ) ...<Widget>[
                                  if (i > 0)
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppTone.isDark
                                          ? AppColors.primary
                                          : AppColors.buttonBorder,
                                    ),
                                  _row(rows[i]),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.notifications_none,
                              size: 20,
                              color: AppTone.positive,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.cropSubmitBody,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 13,
                                  color: AppTone.positive,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        AppButtonPair(
                          primary: AppButton(
                            key: const Key('intake-confirm-submit'),
                            label: l10n.cropSubmitAction,
                            onPressed: () => close(true),
                          ),
                          secondary: AppButton.secondary(
                            key: const Key('intake-confirm-cancel'),
                            label: l10n.cancel,
                            onPressed: () => close(false),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IntakeSummaryRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 2,
            child: Text(
              row.label,
              style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.35),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              row.value,
              style: AppText.listTitle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
