import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/option_row.dart';
import '../data/market_catalog.dart';

class SelectCropPage extends StatelessWidget {
  const SelectCropPage({super.key, this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<MarketGrade> crops = <MarketGrade>[
      for (final MarketGrade grade in marketGrades)
        if (grade.crop) grade,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.selectCrop),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                for (final MarketGrade grade in crops) ...<Widget>[
                  OptionRow(
                    title: gradeTitle(l10n, grade),
                    selected: grade.id == selectedId,
                    bordered: grade.id != selectedId,
                    onTap: () => Navigator.of(context).pop(grade.id),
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
