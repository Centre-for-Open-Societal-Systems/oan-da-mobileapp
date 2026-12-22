import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/picker_field.dart';
import '../../grievances/data/grievance_catalog.dart';
import '../../grievances/presentation/grievance_pickers.dart';
import '../domain/crop_intake.dart';
import '../domain/farmer_crops.dart';
import 'report_intake_form.dart';

/// One report stage. Crop stages use the intake form when it has loaded.
class ReportStagePage extends ConsumerWidget {
  const ReportStagePage({
    super.key,
    required this.title,
    this.intakeForm,
    this.farmerId = '',
    this.submissionId = '',
  });

  final String title;

  /// `planning`, `cultivation`, `sowing`, or `harvesting`.
  final String? intakeForm;
  final String farmerId;
  final String submissionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? form = intakeForm;
    if (form == null || form.isEmpty) {
      return _MissingStage(title: title);
    }
    final AsyncValue<CropIntakeForm?> intake = ref.watch(
      cropStageIntakeProvider(form),
    );
    final AsyncValue<CropFieldValues> saved = submissionId.isEmpty
        ? const AsyncData<CropFieldValues>(CropFieldValues())
        : ref.watch(cropSubmissionProvider('$farmerId|$submissionId'));
    if (intake.isLoading || saved.isLoading) {
      return Scaffold(
        backgroundColor: pageBackground(context),
        body: const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: ListShimmer(rows: 4),
        ),
      );
    }
    final CropIntakeForm? loaded = intake.asData?.value;
    if (loaded == null) {
      return _MissingStage(title: title);
    }
    return ReportIntakeForm(
      title: title,
      form: loaded,
      farmerId: farmerId,
      values: saved.asData?.value ?? const CropFieldValues(),
    );
  }
}

class _MissingStage extends StatelessWidget {
  const _MissingStage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: title),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: EmptyState(
                  icon: Icons.description_outlined,
                  title: l10n.listEmptyTitle,
                  message: l10n.listEmptyMessage,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleStageForm extends StatefulWidget {
  const _SampleStageForm({required this.title});

  final String title;

  @override
  State<_SampleStageForm> createState() => _SampleStageFormState();
}

class _SampleStageFormState extends State<_SampleStageForm> {
  final TextEditingController _provider = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _outcome = TextEditingController();
  String _category = 'credit';
  String _type = 'misuse';
  String _region = 'addis';
  String _zone = '';
  String _woreda = 'akaki';
  String _kebele = 'kebele01';

  @override
  void dispose() {
    _provider.dispose();
    _description.dispose();
    _outcome.dispose();
    super.dispose();
  }

  Future<void> _pick(Widget page, void Function(String id) apply) async {
    final Object? picked = await Navigator.of(context)
        .push<String>(MaterialPageRoute<String>(builder: (_) => page));
    if (picked is String && mounted) {
      setState(() => apply(picked));
    }
  }

  void _applyCategory(String id) {
    _category = id;
    final List<String> types = grievanceTypes[id] ?? grievanceTypes['credit']!;
    if (!types.contains(_type)) {
      _type = types.first;
    }
  }

  void _applyRegion(String id) {
    _region = id;
    _zone = '';
    final List<String> woredas =
        grievanceWoredas[id] ?? grievanceWoredas['addis']!;
    if (!woredas.contains(_woreda)) {
      _woreda = woredas.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? zone = _zone.isEmpty ? null : grievanceZoneName(l10n, _zone);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: widget.title,
            spoken: <String>[
              widget.title,
              l10n.grievanceCategoryTitle,
              grievanceCategoryName(l10n, _category),
              l10n.grievanceFieldType,
              grievanceTypeName(l10n, _type),
              l10n.grievanceFieldRegion,
              grievanceRegionName(l10n, _region),
              l10n.reportFieldZone,
              zone ?? l10n.grievanceZoneHint,
              l10n.grievanceFieldWoreda,
              grievanceWoredaName(l10n, _woreda),
              l10n.reportFieldKebele,
              grievanceKebeleName(l10n, _kebele),
              l10n.reportFieldProvider,
              l10n.grievanceFieldDescription,
              l10n.grievanceFieldOutcome,
              l10n.grievanceSaveContinue,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                PickerField(
                  label: l10n.grievanceCategoryTitle,
                  hint: '',
                  value: grievanceCategoryName(l10n, _category),
                  onTap: () => _pick(
                    GrievanceCategoryPage(selectedId: _category),
                    _applyCategory,
                  ),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.grievanceFieldType,
                  hint: '',
                  value: grievanceTypeName(l10n, _type),
                  onTap: () => _pick(
                    GrievanceTypePage(categoryId: _category, selectedId: _type),
                    (String id) => _type = id,
                  ),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.grievanceFieldRegion,
                  hint: '',
                  icon: Icons.location_on_outlined,
                  value: grievanceRegionName(l10n, _region),
                  onTap: () => _pick(
                    GrievanceRegionPage(selectedId: _region),
                    _applyRegion,
                  ),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.reportFieldZone,
                  hint: l10n.grievanceZoneHint,
                  value: zone,
                  onTap: () => _pick(
                    GrievanceZonePage(regionId: _region, selectedId: _zone),
                    (String id) => _zone = id,
                  ),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.grievanceFieldWoreda,
                  hint: l10n.grievanceWoredaHint,
                  value: grievanceWoredaName(l10n, _woreda),
                  onTap: () => _pick(
                    GrievanceWoredaPage(regionId: _region, selectedId: _woreda),
                    (String id) => _woreda = id,
                  ),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.reportFieldKebele,
                  hint: l10n.grievanceKebeleHint,
                  value: grievanceKebeleName(l10n, _kebele),
                  onTap: () => _pick(
                    GrievanceKebelePage(selectedId: _kebele),
                    (String id) => _kebele = id,
                  ),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.reportFieldProvider,
                  controller: _provider,
                  hint: l10n.reportProviderHint,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.grievanceFieldDescription,
                  controller: _description,
                  hint: l10n.grievanceDescriptionHint,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.grievanceFieldOutcome,
                  controller: _outcome,
                  hint: l10n.grievanceOutcomeHint,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: l10n.grievanceSaveContinue,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
