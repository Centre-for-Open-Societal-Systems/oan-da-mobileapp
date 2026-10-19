import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/option_row.dart';
import '../data/grievance_catalog.dart';

class GrievanceCategoryPage extends StatelessWidget {
  const GrievanceCategoryPage({super.key, required this.selectedId});

  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _PickerScaffold(
      title: l10n.grievanceCategoryTitle,
      children: <Widget>[
        for (final String id in grievanceCategories) ...<Widget>[
          OptionRow(
            title: grievanceCategoryName(l10n, id),
            subtitle: grievanceCategoryHint(l10n, id),
            selected: id == selectedId,
            bordered: id != selectedId,
            onTap: () => Navigator.of(context).pop(id),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class GrievanceTypePage extends StatelessWidget {
  const GrievanceTypePage({
    super.key,
    required this.categoryId,
    required this.selectedId,
  });

  final String categoryId;
  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String category = grievanceCategoryName(l10n, categoryId);
    final List<String> types =
        grievanceTypes[categoryId] ?? grievanceTypes['credit']!;
    return _PickerScaffold(
      title: l10n.grievanceTypeTitle(category),
      intro: l10n.grievanceTypeHint(category),
      children: <Widget>[
        for (final String id in types) ...<Widget>[
          OptionRow(
            title: grievanceTypeName(l10n, id),
            selected: id == selectedId,
            bordered: id != selectedId,
            onTap: () => Navigator.of(context).pop(id),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class GrievanceRegionPage extends StatelessWidget {
  const GrievanceRegionPage({super.key, required this.selectedId});

  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _PickerScaffold(
      title: l10n.grievanceRegionTitle,
      children: <Widget>[
        for (final String id in grievanceRegions) ...<Widget>[
          OptionRow(
            title: grievanceRegionName(l10n, id),
            selected: id == selectedId,
            bordered: id != selectedId,
            onTap: () => Navigator.of(context).pop(id),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class GrievanceWoredaPage extends StatelessWidget {
  const GrievanceWoredaPage({
    super.key,
    required this.regionId,
    required this.selectedId,
  });

  final String regionId;
  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> woredas =
        grievanceWoredas[regionId] ?? grievanceWoredas['addis']!;
    return _PickerScaffold(
      title: l10n.grievanceWoredaTitle(grievanceRegionName(l10n, regionId)),
      children: <Widget>[
        for (final String id in woredas) ...<Widget>[
          OptionRow(
            title: grievanceWoredaName(l10n, id),
            selected: id == selectedId,
            bordered: id != selectedId,
            onTap: () => Navigator.of(context).pop(id),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _PickerScaffold extends StatelessWidget {
  const _PickerScaffold({
    required this.title,
    required this.children,
    this.intro,
  });

  final String title;
  final String? intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: title, showReadScreen: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                if (intro != null) ...<Widget>[
                  Text(
                    intro!,
                    style: AppText.listSubtitle.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                ],
                ...children,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
