import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../application/grievance_list.dart';
import '../data/grievance_catalog.dart';

class TrackGrievancePage extends ConsumerStatefulWidget {
  const TrackGrievancePage({super.key});

  @override
  ConsumerState<TrackGrievancePage> createState() => _TrackGrievancePageState();
}

class _TrackGrievancePageState extends ConsumerState<TrackGrievancePage> {
  final TextEditingController _reference = TextEditingController();
  GrievanceRecord? _found;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.trackGrievanceTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
              children: <Widget>[
                const Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.greenBackground,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 72,
                      child: Icon(
                        Icons.search,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.trackByReference,
                  textAlign: TextAlign.center,
                  style: AppText.section,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _reference,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _track(),
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.trackIdHint,
                    hintStyle: AppText.listSubtitle.copyWith(fontSize: 16),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.body,
                      size: 22,
                    ),
                    filled: true,
                    fillColor: AppColors.statusFill,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: _border,
                    enabledBorder: _border,
                    focusedBorder: _border,
                    disabledBorder: _border,
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(label: l10n.trackAction, onPressed: _track),
                if (_found != null) ...<Widget>[
                  const SizedBox(height: 8),
                  DetailLine(
                    label: l10n.trackStatus,
                    value: grievanceStatusLabel(l10n, _found!.statusId),
                  ),
                  DetailLine(
                    label: l10n.trackLastUpdate,
                    value: grievanceDate(l10n, _found!.updated),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _track() {
    final String query = _reference.text.trim().toLowerCase();
    GrievanceRecord? found;
    for (final GrievanceRecord item in ref.read(grievanceListProvider)) {
      if (item.reference.toLowerCase() == query) {
        found = item;
        break;
      }
    }
    setState(() => _found = found);
  }
}

const OutlineInputBorder _border = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  borderSide: BorderSide.none,
);
