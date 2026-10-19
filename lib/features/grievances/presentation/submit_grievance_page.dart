import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/add_photo_well.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/picker_field.dart';
import '../application/grievance_list.dart';
import '../data/grievance_catalog.dart';
import 'grievance_pickers.dart';

class SubmitGrievancePage extends ConsumerStatefulWidget {
  const SubmitGrievancePage({super.key});

  @override
  ConsumerState<SubmitGrievancePage> createState() =>
      _SubmitGrievancePageState();
}

class _SubmitGrievancePageState extends ConsumerState<SubmitGrievancePage> {
  final TextEditingController _kebele = TextEditingController();
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _description = TextEditingController();
  String _category = 'credit';
  String _type = 'misuse';
  String _region = 'addis';
  String _woreda = 'akaki';
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) {
      return;
    }
    _ready = true;
    _kebele.text = AppLocalizations.of(context).grievanceKebeleDefault;
  }

  @override
  void dispose() {
    _kebele.dispose();
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.submitGrievanceTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                PickerField(
                  label: l10n.grievanceFieldCategory,
                  hint: '',
                  value: grievanceCategoryName(l10n, _category),
                  onTap: () => _pickCategory(context),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.grievanceFieldType,
                  hint: '',
                  value: grievanceTypeName(l10n, _type),
                  onTap: () => _pickType(context),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.grievanceFieldRegion,
                  hint: '',
                  icon: Icons.location_on_outlined,
                  value: grievanceRegionName(l10n, _region),
                  onTap: () => _pickRegion(context),
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.grievanceFieldWoreda,
                  hint: '',
                  value: grievanceWoredaName(l10n, _woreda),
                  onTap: () => _pickWoreda(context),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.grievanceFieldKebele,
                  controller: _kebele,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.grievanceFieldSubject,
                  controller: _subject,
                  hint: l10n.grievanceSubjectHint,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.grievanceFieldDescription,
                  controller: _description,
                  hint: l10n.grievanceDescriptionHint,
                ),
                const SizedBox(height: 16),
                AddPhotoWell(
                  label: l10n.attachEvidence,
                  background: AppColors.statusFill,
                ),
                const SizedBox(height: 16),
                AppButton(label: l10n.submit, onPressed: () => _submit(l10n)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCategory(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceCategoryPage(selectedId: _category),
      ),
    );
    if (!mounted || id == null || id == _category) {
      return;
    }
    final List<String> types = grievanceTypes[id] ?? grievanceTypes['credit']!;
    setState(() {
      _category = id;
      if (!types.contains(_type)) {
        _type = types.first;
      }
    });
  }

  Future<void> _pickType(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            GrievanceTypePage(categoryId: _category, selectedId: _type),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _type = id);
  }

  Future<void> _pickRegion(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceRegionPage(selectedId: _region),
      ),
    );
    if (!mounted || id == null || id == _region) {
      return;
    }
    final List<String> woredas =
        grievanceWoredas[id] ?? grievanceWoredas['addis']!;
    setState(() {
      _region = id;
      if (!woredas.contains(_woreda)) {
        _woreda = woredas.first;
      }
    });
  }

  Future<void> _pickWoreda(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            GrievanceWoredaPage(regionId: _region, selectedId: _woreda),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _woreda = id);
  }

  void _submit(AppLocalizations l10n) {
    final int serial = 12346 + ref.read(grievanceListProvider).length;
    final String subject = _subject.text.trim();
    final String details = _description.text.trim();
    ref
        .read(grievanceListProvider.notifier)
        .add(
          GrievanceRecord(
            id: 'new-$serial',
            reference: grievanceReference(
              regionId: _region,
              woredaId: _woreda,
              categoryId: _category,
              serial: serial,
            ),
            categoryId: _category,
            typeId: _type,
            regionId: _region,
            woredaId: _woreda,
            kebele: _kebele.text.trim().isEmpty
                ? l10n.grievanceKebeleDefault
                : _kebele.text.trim(),
            statusId: 'submitted',
            filed: '14 Oct 2026',
            updated: '14 Oct 2026',
            title: subject.isEmpty ? grievanceTypeName(l10n, _type) : subject,
            description: details.isEmpty ? l10n.grievanceHelpBody : details,
          ),
        );
    Navigator.of(context).pop();
  }
}
