import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/picker_field.dart';
import '../domain/crop_intake.dart';
import '../domain/farmer_crops.dart';

/// Fields taken from a crop-sown intake response.
class ReportIntakeForm extends StatefulWidget {
  const ReportIntakeForm({
    super.key,
    required this.form,
    required this.title,
    this.farmerId = '',
    this.values = const CropFieldValues(),
  });

  final CropIntakeForm form;
  final String title;
  final String farmerId;
  final CropFieldValues values;

  @override
  State<ReportIntakeForm> createState() => _ReportIntakeFormState();
}

class _ReportIntakeFormState extends State<ReportIntakeForm> {
  final Map<String, TextEditingController> _text =
      <String, TextEditingController>{};
  final Map<String, String> _picked = <String, String>{};

  @override
  void initState() {
    super.initState();
    for (final IntakeSection section in widget.form.sections) {
      for (final IntakeField field in section.fields) {
        final String key = _key(section, field);
        final String initial = _initial(section, field);
        if (field.chooses || field.picksDate) {
          if (initial.isNotEmpty) {
            _picked[key] = initial;
          }
          continue;
        }
        _text[key] = TextEditingController(text: initial);
      }
    }
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _text.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: widget.title),
          Expanded(
            child: ListView(
              key: const Key('crop-intake-form'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                for (final IntakeSection section
                    in widget.form.sections) ...<Widget>[
                  Text(
                    section.title,
                    style: AppText.listTitle.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  for (final IntakeField field in section.fields) ...<Widget>[
                    _field(field, section),
                    const SizedBox(height: 14),
                  ],
                ],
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

  Widget _field(IntakeField field, IntakeSection section) {
    final String key = _key(section, field);
    if (field.picksDate) {
      return PickerField(
        label: field.shownLabel,
        hint: '',
        value: _picked[key],
        onTap: () => _pickDate(key),
      );
    }
    if (field.chooses) {
      final String? id = _picked[key];
      String? label;
      for (final IntakeChoice choice in field.choices) {
        if (choice.id == id) {
          label = choice.label;
          break;
        }
      }
      return PickerField(
        label: field.shownLabel,
        hint: '',
        value: label,
        onTap: () => _pickChoice(key, field),
      );
    }
    final TextInputType keyboard =
        field.dataType == 'integer' || field.dataType == 'number'
        ? TextInputType.number
        : TextInputType.text;
    return AppTextField(
      label: field.shownLabel,
      controller: _text[key]!,
      keyboardType: keyboard,
      readOnly: field.readOnly,
    );
  }

  Future<void> _pickDate(String key) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) {
      return;
    }
    final String month = picked.month.toString().padLeft(2, '0');
    final String day = picked.day.toString().padLeft(2, '0');
    setState(() => _picked[key] = '${picked.year}-$month-$day');
  }

  Future<void> _pickChoice(String key, IntakeField field) async {
    final IntakeChoice? picked = await showModalBottomSheet<IntakeChoice>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheetContext) {
        String query = '';
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheet) {
            final String needle = query.trim().toLowerCase();
            final List<IntakeChoice> shown = needle.isEmpty
                ? field.choices
                : field.choices
                      .where(
                        (IntakeChoice choice) =>
                            choice.label.toLowerCase().contains(needle),
                      )
                      .toList();
            final double height = MediaQuery.sizeOf(context).height * 0.6;
            return SafeArea(
              child: SizedBox(
                height: height,
                child: Column(
                  children: <Widget>[
                    if (field.choices.length > 8)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: TextField(
                          style: AppFieldStyle.textStyle(
                            AppFieldStyle.hasText(query),
                          ),
                          decoration: AppFieldStyle.decoration(
                            filled: AppFieldStyle.hasText(query),
                            hintText: field.label,
                          ),
                          onChanged: (String value) =>
                              setSheet(() => query = value),
                        ),
                      ),
                    Expanded(
                      child: ListView(
                        children: <Widget>[
                          for (final IntakeChoice choice in shown)
                            ListTile(
                              title: Text(choice.label),
                              onTap: () =>
                                  Navigator.of(sheetContext).pop(choice),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _picked[key] = picked.id);
    }
  }

  String _initial(IntakeSection section, IntakeField field) {
    final String saved = widget.values.value(section.id, field.name);
    if (saved.isNotEmpty) {
      return saved;
    }
    if (field.name == 'farmer_id') {
      return widget.farmerId;
    }
    return '';
  }

  String _key(IntakeSection section, IntakeField field) {
    return '${section.id}.${field.name}';
  }
}
