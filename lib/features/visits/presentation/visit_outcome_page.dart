import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';
import 'visit_widgets.dart';

/// Logged outcome for a farm visit. Without [detail] it shows the sample visit.
class VisitOutcomePage extends ConsumerStatefulWidget {
  const VisitOutcomePage({super.key, this.detail});

  final DaVisitDetail? detail;

  @override
  ConsumerState<VisitOutcomePage> createState() => _VisitOutcomePageState();
}

class _VisitOutcomePageState extends ConsumerState<VisitOutcomePage> {
  final TextEditingController _type = TextEditingController();
  final TextEditingController _purpose = TextEditingController();
  final TextEditingController _response = TextEditingController();
  final TextEditingController _observed = TextEditingController();
  final TextEditingController _advice = TextEditingController();
  final TextEditingController _inputs = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _nextNote = TextEditingController();
  final List<_PendingUpload> _uploads = <_PendingUpload>[];
  final List<_AdvisoryDraft> _advisory = <_AdvisoryDraft>[];
  final String _clientOpId = newClientOpId();
  String _nextChoice = 'None';
  String _category = 'Crop';
  DateTime _nextDate = DateTime.now();
  TimeOfDay _nextTime = const TimeOfDay(hour: 9, minute: 0);
  bool _filled = false;
  bool _saving = false;
  String _error = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) {
      return;
    }
    final DaVisitDetail? detail = widget.detail;
    if (detail == null) {
      _purpose.clear();
      _response.clear();
      _observed.clear();
      _advice.clear();
      _inputs.clear();
      _next.clear();
    } else {
      _type.text = detail.visitType;
      _purpose.text = detail.purpose;
      _response.text = detail.outcome;
      _observed.clear();
      _advice.clear();
      _inputs.clear();
      _nextChoice = _canonicalNext(detail.nextActionType);
      for (final VisitAdvisoryQa item in detail.advisoryQa) {
        _advisory.add(
          _AdvisoryDraft(question: item.question, answer: item.answer),
        );
      }
      if (_isAdvisory && _advisory.isEmpty) {
        _advisory.add(_AdvisoryDraft());
      }
    }
    _filled = true;
  }

  bool get _isAdvisory =>
      (widget.detail?.visitType ?? '').trim().toLowerCase() == 'advisory';

  @override
  void dispose() {
    _type.dispose();
    _purpose.dispose();
    _response.dispose();
    _observed.dispose();
    _advice.dispose();
    _inputs.dispose();
    _next.dispose();
    _nextNote.dispose();
    for (final _AdvisoryDraft item in _advisory) {
      item.dispose();
    }
    super.dispose();
  }

  String _outcomeSubtitle(AppLocalizations l10n) {
    final DaVisitDetail? detail = widget.detail;
    if (detail == null) {
      return '';
    }
    final String prefix = l10n.logVisitOutcome;
    final List<String> parts = <String>[
      prefix,
      if (detail.farmerName.isNotEmpty) detail.farmerName,
      if (detail.kebele.isNotEmpty) detail.kebele,
      if (detail.scheduledAt != null) _outcomeWhen(detail.scheduledAt!),
    ];
    if (parts.length == 1 && detail.name.isNotEmpty) {
      parts.add(detail.name);
    }
    return parts.join(' · ');
  }

  String _outcomeWhen(DateTime at) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final String hour = at.hour.toString().padLeft(2, '0');
    final String minute = at.minute.toString().padLeft(2, '0');
    return '${at.day} ${months[at.month - 1]} $hour:$minute';
  }

  String _canonicalNext(String raw) {
    final String lower = raw.trim().toLowerCase();
    if (lower.isEmpty ||
        lower == 'none' ||
        lower == 'unknown' ||
        lower == 'null') {
      return 'None';
    }
    if (lower.contains('follow')) {
      return 'Follow-up visit';
    }
    if (lower == 'task') {
      return 'Task';
    }
    return raw.trim();
  }

  String _nextLabel(AppLocalizations l10n, String value) {
    return switch (value) {
      'None' => l10n.visitNextNone,
      'Follow-up visit' => l10n.visitNextFollowUp,
      'Task' => l10n.visitNextTask,
      _ => value,
    };
  }

  String _nextValue(AppLocalizations l10n, String label) {
    if (label == l10n.visitNextNone) {
      return 'None';
    }
    if (label == l10n.visitNextFollowUp) {
      return 'Follow-up visit';
    }
    if (label == l10n.visitNextTask) {
      return 'Task';
    }
    return label;
  }

  List<String> _nextOptions(AppLocalizations l10n) {
    final List<String> options = <String>[
      l10n.visitNextNone,
      l10n.visitNextFollowUp,
      l10n.visitNextTask,
    ];
    final String current = _nextLabel(l10n, _nextChoice);
    if (!options.contains(current)) {
      options.add(current);
    }
    return options;
  }

  Future<String?> _pickFile() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const <String>['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (!mounted || file == null) {
        return null;
      }
      final String name = file.name.trim();
      if (name.isEmpty) {
        return null;
      }
      return name;
    } on Object {
      return null;
    }
  }

  Future<void> _pickEvidence() async {
    final String? name = await _pickFile();
    if (name == null || !mounted) {
      return;
    }
    if (_uploads.any((_PendingUpload item) => item.name == name)) {
      return;
    }
    setState(() {
      _uploads.add(_PendingUpload(name: name, category: _category));
    });
  }

  Future<void> _replace(int index) async {
    final String? name = await _pickFile();
    if (name != null && mounted && index >= 0 && index < _uploads.length) {
      setState(() => _uploads[index].name = name);
    }
  }

  Future<void> _pickNextTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _nextTime,
    );
    if (picked != null && mounted) {
      setState(() => _nextTime = picked);
    }
  }

  String _clockTime(TimeOfDay time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _pickNextDate() async {
    final DateTime today = DateTime.now();
    final DateTime initial = _nextDate.isBefore(today) ? today : _nextDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 5),
    );
    if (picked != null && mounted) {
      setState(() {
        _nextDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  String _isoDate(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  String _categoryLabel(AppLocalizations l10n, String value) {
    return switch (value) {
      'Land' => l10n.visitCategoryLand,
      'Animal' => l10n.visitCategoryAnimal,
      'Document' => l10n.visitCategoryDocument,
      _ => l10n.visitCategoryCrop,
    };
  }

  String _categoryValue(AppLocalizations l10n, String label) {
    if (label == l10n.visitCategoryLand) {
      return 'Land';
    }
    if (label == l10n.visitCategoryAnimal) {
      return 'Animal';
    }
    if (label == l10n.visitCategoryDocument) {
      return 'Document';
    }
    return 'Crop';
  }

  Future<void> _submit() async {
    final String name = widget.detail?.name.trim() ?? '';
    if (name.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    if (_saving) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Map<String, String>> advisory = <Map<String, String>>[
      for (final _AdvisoryDraft item in _advisory)
        if (item.question.text.trim().isNotEmpty)
          <String, String>{
            'question': item.question.text.trim(),
            'answer': item.answer.text.trim(),
          },
    ];
    if (_isAdvisory && advisory.isEmpty) {
      setState(() => _error = l10n.visitAdvisoryRequired);
      return;
    }
    if (!_isAdvisory && _observed.text.trim().isEmpty) {
      setState(() => _error = l10n.visitObservedRequired);
      return;
    }
    if (_nextChoice != 'None' && _isoDate(_nextDate).isEmpty) {
      setState(() => _error = l10n.visitNextWhenRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    final Map<String, Object?> next = <String, Object?>{'type': _nextChoice};
    if (_nextChoice != 'None') {
      final String note = _nextNote.text.trim();
      if (note.isNotEmpty) {
        next['note'] = note;
      }
      next['date'] = _isoDate(_nextDate);
      next['time'] = _clockTime(_nextTime);
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .submitVisit(name, <String, Object?>{
            'purpose': _purpose.text.trim(),
            'farmer_response': _response.text.trim(),
            if (!_isAdvisory) 'observed': _observed.text.trim(),
            if (!_isAdvisory) 'advice_given': _advice.text.trim(),
            'inputs_actions': _inputs.text.trim(),
            'next_action': next,
            if (_isAdvisory) 'advisory_qa': advisory,
            'client_op_id': _clientOpId,
          });
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(() {
          _saving = false;
          _error = result.message ?? '';
        });
        return;
      }
      final String message = result.message ?? '';
      if (message.isNotEmpty) {
        await openAppSuccessPage(context, title: message);
        if (!mounted) {
          return;
        }
      }
      Navigator.of(context).pop(message);
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.startFarmVisit,
            spoken: <String>[
              l10n.logVisitOutcome,
              _outcomeSubtitle(l10n),
              l10n.visitPurpose,
              l10n.farmerResponse,
              l10n.visitObserved,
              l10n.visitAdvice,
              l10n.visitInputs,
              l10n.visitNext,
              l10n.visitPhotos,
              l10n.visitSubmit,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              key: const Key('visit-outcome-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.greenBackground,
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: SizedBox.square(
                            dimension: 42,
                            child: Icon(
                              Icons.article_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.logVisitOutcome,
                                style: AppText.listTitle.copyWith(fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _outcomeSubtitle(l10n),
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (widget.detail != null) ...<Widget>[
                  AppTextField(
                    label: l10n.visitType,
                    controller: _type,
                    readOnly: true,
                  ),
                  const SizedBox(height: 14),
                ],
                AppTextField(label: l10n.visitPurpose, controller: _purpose),
                const SizedBox(height: 14),
                AppTextField(label: l10n.farmerResponse, controller: _response),
                const SizedBox(height: 14),
                if (_isAdvisory) ...<Widget>[
                  for (
                    int index = 0;
                    index < _advisory.length;
                    index++
                  ) ...<Widget>[
                    AppTextField(
                      label: l10n.visitAdvisoryQuestion,
                      controller: _advisory[index].question,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: l10n.visitAdvisoryAnswer,
                      controller: _advisory[index].answer,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () {
                        setState(() => _advisory.add(_AdvisoryDraft()));
                      },
                      child: Text(l10n.visitAdvisoryAdd),
                    ),
                  ),
                  const SizedBox(height: 14),
                ] else ...<Widget>[
                  AppTextField(
                    label: l10n.visitObserved,
                    controller: _observed,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: l10n.visitAdvice,
                    controller: _advice,
                    maxLines: 3,
                  ),
                ],
                const SizedBox(height: 14),
                AppTextField(label: l10n.visitInputs, controller: _inputs),
                const SizedBox(height: 14),
                if (widget.detail == null)
                  AppTextField(label: l10n.visitNext, controller: _next)
                else ...<Widget>[
                  _NextActionField(
                    label: l10n.visitNextAction,
                    value: _nextLabel(l10n, _nextChoice),
                    options: _nextOptions(l10n),
                    onChanged: (String label) {
                      setState(() => _nextChoice = _nextValue(l10n, label));
                    },
                  ),
                  if (_nextChoice != 'None') ...<Widget>[
                    const SizedBox(height: 14),
                    AppTextField(
                      label: l10n.visitNextNote,
                      controller: _nextNote,
                    ),
                    const SizedBox(height: 14),
                    _DateField(
                      label: l10n.visitNextDate,
                      value: _isoDate(_nextDate),
                      onTap: _pickNextDate,
                    ),
                    const SizedBox(height: 14),
                    _DateField(
                      label: l10n.visitNextTime,
                      value: _clockTime(_nextTime),
                      onTap: _pickNextTime,
                    ),
                  ],
                ],
                const SizedBox(height: 14),
                _NextActionField(
                  label: l10n.visitEvidenceCategory,
                  value: _categoryLabel(l10n, _category),
                  options: <String>[
                    l10n.visitCategoryCrop,
                    l10n.visitCategoryLand,
                    l10n.visitCategoryAnimal,
                    l10n.visitCategoryDocument,
                  ],
                  onChanged: (String label) {
                    setState(() => _category = _categoryValue(l10n, label));
                  },
                ),
                const SizedBox(height: 14),
                Text(l10n.visitPhotos, style: AppText.meta),
                const SizedBox(height: 8),
                Semantics(
                  button: true,
                  label: l10n.visitUpload,
                  child: GestureDetector(
                    onTap: _pickEvidence,
                    behavior: HitTestBehavior.opaque,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.greenBackground,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 112,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(
                              Icons.file_upload_outlined,
                              color: AppColors.outlinedLabel,
                              size: 26,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.visitUpload,
                              textAlign: TextAlign.center,
                              style: AppText.listSubtitle.copyWith(
                                color: AppColors.outlinedLabel,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_uploads.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  DecoratedBox(
                    decoration: visitCardDecoration(),
                    child: Column(
                      children: <Widget>[
                        for (
                          int index = 0;
                          index < _uploads.length;
                          index++
                        ) ...<Widget>[
                          if (index > 0)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.homeCardBorder,
                            ),
                          _DocumentRow(
                            title: _uploads[index].name,
                            meta: _categoryLabel(
                              l10n,
                              _uploads[index].category,
                            ),
                            warning: false,
                            viewLabel: l10n.visitView,
                            replaceLabel: l10n.visitReplace,
                            onReplace: () => _replace(index),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (_error.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    _error,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.priceDown,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: VisitActionButton(
                        label: l10n.visitSaveDraft,
                        filled: false,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: VisitActionButton(
                        label: l10n.visitSubmit,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.title,
    required this.meta,
    required this.warning,
    required this.viewLabel,
    required this.replaceLabel,
    required this.onReplace,
  });

  final String title;
  final String meta;
  final bool warning;
  final String viewLabel;
  final String replaceLabel;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.description_outlined,
            color: AppColors.outlinedLabel,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                if (meta.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            warning ? Icons.access_time : Icons.check_circle,
            color: warning ? AppColors.warningAction : AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              VisitLink(label: viewLabel, onTap: () {}),
              VisitLink(label: replaceLabel, onTap: onReplace),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextActionField extends StatelessWidget {
  const _NextActionField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        return MenuAnchor(
          alignmentOffset: const Offset(0, 6),
          style: MenuStyle(
            backgroundColor: const WidgetStatePropertyAll<Color>(
              AppColors.surface,
            ),
            surfaceTintColor: const WidgetStatePropertyAll<Color>(
              AppColors.surface,
            ),
            elevation: const WidgetStatePropertyAll<double>(6),
            padding: const WidgetStatePropertyAll<EdgeInsets>(
              EdgeInsets.symmetric(vertical: 4),
            ),
            shape: const WidgetStatePropertyAll<OutlinedBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            minimumSize: WidgetStatePropertyAll<Size>(Size(width, 0)),
            maximumSize: WidgetStatePropertyAll<Size>(Size(width, 280)),
          ),
          menuChildren: <Widget>[
            for (final String option in options)
              MenuItemButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStatePropertyAll<Color>(
                    option == value
                        ? AppColors.greenBackground
                        : AppColors.surface,
                  ),
                  padding: const WidgetStatePropertyAll<EdgeInsets>(
                    EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  minimumSize: WidgetStatePropertyAll<Size>(Size(width, 48)),
                ),
                onPressed: () => onChanged(option),
                child: SizedBox(
                  width: width - 28,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          option,
                          style: AppText.listTitle.copyWith(
                            fontSize: 16,
                            fontWeight: option == value
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: option == value
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (option == value)
                        const Icon(
                          Icons.check,
                          color: AppColors.primary,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
          ],
          builder:
              (BuildContext context, MenuController controller, Widget? _) {
                final bool open = controller.isOpen;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label.toUpperCase(), style: AppText.meta),
                    const SizedBox(height: 8),
                    Semantics(
                      button: true,
                      label: '$label $value',
                      child: GestureDetector(
                        onTap: () {
                          if (open) {
                            controller.close();
                          } else {
                            controller.open();
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppFieldStyle.fill(
                              AppFieldStyle.hasText(value),
                            ),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.4,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    value,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Icon(
                                  open
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: AppColors.textPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
        );
      },
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: '$label $value',
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppFieldStyle.fill(AppFieldStyle.hasText(value)),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                border: Border.all(color: AppColors.primary, width: 1.4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        value,
                        style: AppText.listTitle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.textPrimary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AdvisoryDraft {
  _AdvisoryDraft({String question = '', String answer = ''})
    : question = TextEditingController(text: question),
      answer = TextEditingController(text: answer);

  final TextEditingController question;
  final TextEditingController answer;

  void dispose() {
    question.dispose();
    answer.dispose();
  }
}

class _PendingUpload {
  _PendingUpload({required this.name, required this.category});

  String name;
  final String category;
}
