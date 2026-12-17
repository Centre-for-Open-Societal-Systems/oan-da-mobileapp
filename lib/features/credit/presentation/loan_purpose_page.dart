import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/option_row.dart';
import '../data/credit_catalog.dart';

class LoanPurposePage extends StatelessWidget {
  const LoanPurposePage({super.key, required this.selectedId});

  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.loanPurpose),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                for (final String id in loanPurposes) ...<Widget>[
                  OptionRow(
                    title: purposeLabel(l10n, id),
                    selected: id == selectedId,
                    bordered: id != selectedId,
                    onTap: () => Navigator.of(context).pop(id),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String purposeLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'seeds' => l10n.purposeSeeds,
    'fertilizer' => l10n.purposeFertilizer,
    'livestock' => l10n.livestock,
    'equipment' => l10n.purposeEquipment,
    _ => l10n.purposeOther,
  };
}
