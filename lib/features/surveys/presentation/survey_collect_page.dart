import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../reports/presentation/report_fields.dart';

/// Collects one farmer's answers for a survey.
class SurveyCollectPage extends ConsumerStatefulWidget {
  const SurveyCollectPage({
    super.key,
    required this.surveyId,
    this.farmerTotal = 0,
    this.onSubmitted,
  });

  final String surveyId;
  final int farmerTotal;

  /// Called after a response is saved.
  final VoidCallback? onSubmitted;

  @override
  ConsumerState<SurveyCollectPage> createState() => _SurveyCollectPageState();
}

class _SurveyCollectPageState extends ConsumerState<SurveyCollectPage> {
  SurveyForm? _form;
  List<RegistryFarmer> _farmers = const <RegistryFarmer>[];
  int _total = 0;
  bool _loading = true;
  bool _menuOpen = false;
  String _farmerId = '';
  int _step = 0;
  String _consent = '';
  bool _showErrors = false;
  bool _submitting = false;
  bool _done = false;
  String? _error;
  String _startedAt = '';
  String? _completedAt;
  String? _opId;
  final Set<String> _submitted = <String>{};
  final Map<String, String> _ratings = <String, String>{};
  final Map<String, List<String>> _multi = <String, List<String>>{};
  final Map<String, TextEditingController> _texts =
      <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _texts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.survey(widget.surveyId),
        api.farmersAll(searchText: 'FR-', pageSize: 500),
      ]);
      if (!mounted) {
        return;
      }
      final SurveyForm? form = results[0].ok
          ? surveyFormFromResponse(results[0].json)
          : null;
      if (form != null) {
        for (final SurveyParameter parameter in form.parameters) {
          if (parameter.type == 'text') {
            _texts.putIfAbsent(parameter.id, TextEditingController.new);
          }
        }
      }
      setState(() {
        _form = form;
        _farmers = farmersFromResponse(results[1].json);
        _total = farmersTotalFromResponse(results[1].json);
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  /// Reloads the survey so progress and answered farmers are current.
  Future<void> _refresh() async {
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .survey(widget.surveyId);
      final SurveyForm? form = result.ok
          ? surveyFormFromResponse(result.json)
          : null;
      if (!mounted || form == null) {
        return;
      }
      for (final SurveyParameter parameter in form.parameters) {
        if (parameter.type == 'text') {
          _texts.putIfAbsent(parameter.id, TextEditingController.new);
        }
      }
      setState(() => _form = form);
    } on Object {
      // The response is saved; the farmer stays marked as answered.
    }
  }

  bool _answered(SurveyForm form, RegistryFarmer farmer) =>
      form.hasAnswered(farmer) || _submitted.contains(_surveyFarmerId(farmer));

  RegistryFarmer? get _farmer {
    for (final RegistryFarmer farmer in _farmers) {
      if (farmer.farmerId == _farmerId) {
        return farmer;
      }
    }
    return null;
  }

  List<SurveyParameter> _steps(SurveyForm form) {
    final SurveyParameter? consent = form.consent;
    if (_consent == 'declined' && consent != null) {
      return <SurveyParameter>[consent];
    }
    return <SurveyParameter>[?consent, ...form.asked];
  }

  bool _filled(SurveyParameter parameter) {
    switch (parameter.type) {
      case 'rating':
        return (_ratings[parameter.id] ?? '').isNotEmpty;
      case 'text':
        return (_texts[parameter.id]?.text.trim() ?? '').isNotEmpty;
      case 'multi':
        return (_multi[parameter.id] ?? const <String>[]).isNotEmpty;
      default:
        return true;
    }
  }

  int _missing(SurveyForm form) {
    var count = 0;
    for (final SurveyParameter parameter in form.asked) {
      if (parameter.required && !_filled(parameter)) {
        count += 1;
      }
    }
    return count;
  }

  String _autoValue(SurveyParameter parameter, RegistryFarmer farmer) {
    final String hint = '${parameter.prompt} ${parameter.prefill}'
        .toLowerCase();
    if (hint.contains('kebele')) {
      return farmer.kebele;
    }
    return farmer.regId;
  }

  Future<void> _selectFarmer(String id) async {
    final SurveyForm? form = _form;
    if (_submitting ||
        (form != null &&
            _farmers.any(
              (RegistryFarmer farmer) =>
                  farmer.farmerId == id && _answered(form, farmer),
            ))) {
      return;
    }
    setState(() {
      _startedAt = _localDateTime(DateTime.now());
      _completedAt = null;
      _opId = null;
      _farmerId = id;
      _menuOpen = false;
      _step = 0;
      _consent = '';
      _ratings.clear();
      _multi.clear();
      for (final TextEditingController controller in _texts.values) {
        controller.clear();
      }
      _showErrors = false;
      _error = null;
      _done = false;
    });
  }

  Future<void> _submit(SurveyForm form, RegistryFarmer farmer) async {
    if (_submitting || _done || _answered(form, farmer)) {
      return;
    }
    final bool declined = _consent == 'declined';
    if (!declined && _missing(form) > 0) {
      setState(() {
        _showErrors = true;
        _error = null;
      });
      return;
    }
    if (!declined && _consent != 'granted' && form.consent != null) {
      setState(() {
        _showErrors = true;
        _step = 0;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final Map<String, Object?> answers = <String, Object?>{};
    if (!declined) {
      for (final SurveyParameter parameter in form.asked) {
        switch (parameter.type) {
          case 'multi':
            {
              final List<String> selected = _multi[parameter.id] ?? <String>[];
              if (selected.isNotEmpty) {
                answers[parameter.id] = selected;
              }
            }
          case 'text':
            {
              final String text = _texts[parameter.id]?.text.trim() ?? '';
              if (text.isNotEmpty) {
                answers[parameter.id] = text;
              }
            }
          default:
            {
              final String value = _ratings[parameter.id] ?? '';
              if (value.isNotEmpty) {
                answers[parameter.id] = value;
              }
            }
        }
      }
    }
    final String farmerId = _surveyFarmerId(farmer);
    final String opId = _opId ??= _clientOpId();
    final String completedAt = _completedAt ??= _localDateTime(DateTime.now());
    final String startedAt =
        _startedAt.isNotEmpty && _startedAt.compareTo(completedAt) <= 0
        ? _startedAt
        : completedAt;
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .submitSurveyResponse(widget.surveyId, <String, Object?>{
            'farmer_id': farmerId,
            'consent': declined ? 'declined' : 'granted',
            'answers': answers,
            if (farmer.kebele.isNotEmpty) 'kebele': farmer.kebele,
            'sync_state': declined ? 'Declined' : 'Synced',
            'client_op_id': opId,
            'started_at': startedAt,
            'completed_at': completedAt,
          });
      final String? failure = _failureMessage(result);
      if (failure == null) {
        widget.onSubmitted?.call();
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = failure;
        _done = failure == null;
        if (_done) {
          _submitted.add(farmerId);
        }
      });
      if (_done) {
        await _refresh();
      }
    } on Object {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _advance(SurveyForm form, RegistryFarmer farmer) {
    final List<SurveyParameter> steps = _steps(form);
    final bool last = _step >= steps.length - 1;
    if (_consent == 'declined' || last) {
      _submit(form, farmer);
      return;
    }
    setState(() => _step += 1);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SurveyForm? form = _form;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: form == null || form.name.isEmpty ? l10n.survey : form.name,
            backgroundColor: AppTone.card,
            foregroundColor: AppTone.ink,
            showReadScreen: false,
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : form == null
                ? Center(
                    child: Text(
                      l10n.surveyEmpty,
                      style: AppText.listSubtitle.copyWith(fontSize: 14),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    children: <Widget>[
                      _summary(l10n, form),
                      const SizedBox(height: 12),
                      if (_farmer == null)
                        _begin(l10n, form)
                      else
                        _response(l10n, form, _farmer!),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _summary(AppLocalizations l10n, SurveyForm form) {
    final int total = _total > 0
        ? _total
        : widget.farmerTotal > 0
        ? widget.farmerTotal
        : form.targetFarmers;
    final RegistryFarmer? farmer = _farmer;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(form.name, style: AppText.pageTitle.copyWith(fontSize: 22)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (form.templateVersion.isNotEmpty)
                _chip(
                  l10n.surveyTemplateChip(form.templateVersion),
                  foreground: const Color(0xFF1E3A8A),
                  background: const Color(0xFFDBEAFE),
                ),
              if (form.type.isNotEmpty)
                _chip(
                  form.type,
                  foreground: AppColors.textSecondary,
                  background: AppColors.statusFill,
                ),
              if (form.estMinutes > 0)
                _chip(
                  l10n.surveyMinutes(form.estMinutes),
                  foreground: AppColors.primary,
                  background: AppColors.creditFill,
                ),
              if (form.status.isNotEmpty)
                _chip(
                  _statusLabel(l10n, form.status),
                  foreground: _statusColor(form.status),
                  background: AppColors.creditFill,
                  border: _statusColor(form.status),
                  dot: true,
                ),
            ],
          ),
          const SizedBox(height: 16),
          _meta(l10n.surveyWindow, _window(form)),
          _meta(l10n.surveyLanguages, form.languages.join(', ')),
          _meta(
            l10n.surveyProgress,
            l10n.surveyProgressFarmers(form.collected, total),
          ),
          const SizedBox(height: 8),
          ReportFieldLabel(
            label: l10n.visitsFarmer,
            child: AppSelectMenu(
              key: const Key('survey-farmer-menu'),
              label: '',
              hint: l10n.surveySelectFarmer,
              panelHint: l10n.surveySelectFarmer,
              value: farmer == null ? '' : _farmerLabel(farmer),
              open: _menuOpen,
              emphasized: true,
              options: <AppSelectOption>[
                for (final RegistryFarmer item in _farmers)
                  _farmerOption(l10n, form, item),
              ],
              selectedId: _farmerId,
              onOpen: () => setState(() => _menuOpen = !_menuOpen),
              onSelect: _selectFarmer,
            ),
          ),
          if (farmer != null) ...<Widget>[
            const SizedBox(height: 12),
            _autoBox(form, farmer),
          ],
        ],
      ),
    );
  }

  AppSelectOption _farmerOption(
    AppLocalizations l10n,
    SurveyForm form,
    RegistryFarmer farmer,
  ) {
    final bool answered = _answered(form, farmer);
    return AppSelectOption(
      id: farmer.farmerId,
      label: farmer.name.isEmpty ? _surveyFarmerId(farmer) : farmer.name,
      subtitle: <String>[
        if (farmer.regId.isNotEmpty) farmer.regId,
        if (farmer.kebele.isNotEmpty) farmer.kebele,
      ].join(' · '),
      badge: answered ? l10n.surveyFarmerAnswered : '',
      enabled: !answered,
    );
  }

  Widget _autoBox(SurveyForm form, RegistryFarmer farmer) {
    final List<SurveyParameter> autos = form.autos;
    final List<SurveyParameter> rows = autos.isEmpty
        ? const <SurveyParameter>[]
        : autos;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.statusFill,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          children: <Widget>[
            if (rows.isEmpty) ...<Widget>[
              _autoRow(
                AppLocalizations.of(context).farmerIdLabel,
                farmer.regId,
              ),
              _autoRow(
                AppLocalizations.of(context).reportFieldKebele,
                farmer.kebele,
              ),
            ] else
              for (final SurveyParameter parameter in rows)
                _autoRow(parameter.prompt, _autoValue(parameter, farmer)),
          ],
        ),
      ),
    );
  }

  Widget _autoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(fontSize: 14),
            ),
          ),
          Text(value, style: AppText.listTitle.copyWith(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _begin(AppLocalizations l10n, SurveyForm form) {
    return _card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 72),
        child: Column(
          children: <Widget>[
            Text(
              l10n.surveyBegin,
              textAlign: TextAlign.center,
              style: AppText.listTitle.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.surveyQuestionsConsent(form.asked.length),
              textAlign: TextAlign.center,
              style: AppText.listSubtitle.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _response(
    AppLocalizations l10n,
    SurveyForm form,
    RegistryFarmer farmer,
  ) {
    final List<SurveyParameter> steps = _steps(form);
    final int index = _step.clamp(0, steps.length - 1);
    final SurveyParameter current = steps[index];
    final int answered = form.asked.where(_filled).length;
    final int missing = _missing(form);
    final bool last = index >= steps.length - 1;
    final String action = _consent == 'declined'
        ? l10n.surveyEnd
        : last
        ? l10n.surveySubmit
        : l10n.surveyNext;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.surveyResponseFor(farmer.name),
            style: AppText.pageTitle.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.surveyResponseHint,
            style: AppText.listSubtitle.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Text(
                l10n.surveyAnsweredOf(answered, form.asked.length),
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
              const SizedBox(width: 12),
              Expanded(child: _bar(answered, form.asked.length)),
            ],
          ),
          if (_showErrors && missing > 0) ...<Widget>[
            const SizedBox(height: 12),
            _banner(
              title: l10n.surveyMissingTitle,
              body: missing == 1
                  ? l10n.surveyMissingOne
                  : l10n.surveyMissingMany(missing),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.buttonBorder),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (int step = 0; step < steps.length; step++) ...<Widget>[
                  if (step > 0) const SizedBox(width: 8),
                  _stepChip(form, steps[step], step, step == index),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.buttonBorder),
          const SizedBox(height: 16),
          _question(l10n, form, current, index),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            _banner(body: _error!),
          ],
          if (_done) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.surveySubmitted,
              style: AppText.listTitle.copyWith(color: AppColors.primary),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              _footerButton(
                label: l10n.surveyPrevious,
                primary: false,
                enabled: index > 0 && !_submitting,
                onPressed: () => setState(() => _step = index - 1),
              ),
              const Spacer(),
              Flexible(
                child: _footerButton(
                  label: action,
                  primary: true,
                  enabled: !_submitting && !_done,
                  buttonKey: const Key('survey-next'),
                  onPressed: () => _advance(form, farmer),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _question(
    AppLocalizations l10n,
    SurveyForm form,
    SurveyParameter parameter,
    int index,
  ) {
    final bool needs = _showErrors && parameter.required && !_filled(parameter);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                _typeLabel(parameter.type),
                style: AppText.listSubtitle.copyWith(fontSize: 14),
              ),
            ),
            _chip(
              parameter.type,
              foreground: AppColors.textSecondary,
              background: AppColors.surface,
              border: AppColors.buttonBorder,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (!parameter.isConsent)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              l10n.surveyQuestionOf(
                _questionNumber(form, index),
                form.asked.length,
              ),
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
          ),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              if (!parameter.isConsent)
                TextSpan(
                  text:
                      '${l10n.surveyQuestionLabel(_questionNumber(form, index))} ',
                  style: AppText.listTitle.copyWith(
                    fontSize: 18,
                    color: AppColors.primary,
                  ),
                ),
              TextSpan(
                text: parameter.prompt,
                style: AppText.listTitle.copyWith(fontSize: 18),
              ),
              if (parameter.required)
                TextSpan(
                  text: ' *',
                  style: AppText.listTitle.copyWith(
                    fontSize: 18,
                    color: AppColors.priceDown,
                  ),
                ),
            ],
          ),
        ),
        if (parameter.helper.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            parameter.helper,
            style: AppText.listSubtitle.copyWith(fontSize: 13),
          ),
        ],
        const SizedBox(height: 14),
        if (parameter.isConsent) _consentChoices(l10n),
        if (parameter.type == 'rating') _rating(parameter),
        if (parameter.type == 'multi') _choices(parameter),
        if (parameter.type == 'text') _textField(parameter),
        if (needs && !parameter.isConsent) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            l10n.surveyNeedsAnswer,
            style: AppText.listSubtitle.copyWith(
              fontSize: 14,
              color: AppColors.priceDown,
            ),
          ),
        ],
      ],
    );
  }

  Widget _consentChoices(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _choice(
                label: l10n.surveyConsentContinue,
                selected: _consent == 'granted',
                onTap: () => setState(() => _consent = 'granted'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _choice(
                label: l10n.surveyConsentDecline,
                selected: _consent == 'declined',
                onTap: () => setState(() {
                  _consent = 'declined';
                  _step = 0;
                }),
              ),
            ),
          ],
        ),
        if (_consent == 'declined') ...<Widget>[
          const SizedBox(height: 12),
          Text(
            l10n.surveyDeclinedNote,
            style: AppText.listSubtitle.copyWith(fontSize: 14),
          ),
        ],
      ],
    );
  }

  Widget _rating(SurveyParameter parameter) {
    final String selected = _ratings[parameter.id] ?? '';
    return Row(
      children: <Widget>[
        for (int score = 1; score <= 5; score++) ...<Widget>[
          if (score > 1) const SizedBox(width: 8),
          Expanded(child: _score(parameter.id, '$score', selected == '$score')),
        ],
      ],
    );
  }

  Widget _score(String id, String score, bool selected) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        onTap: () => setState(() => _ratings[id] = score),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.buttonBorder,
            ),
          ),
          child: Text(
            score,
            style: AppText.listTitle.copyWith(
              fontSize: 16,
              color: selected ? AppColors.onFilled : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _choices(SurveyParameter parameter) {
    final List<String> selected = _multi[parameter.id] ?? const <String>[];
    return Column(
      children: <Widget>[
        for (
          int index = 0;
          index < parameter.options.length;
          index += 2
        ) ...<Widget>[
          if (index > 0) const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: _option(
                  parameter,
                  parameter.options[index],
                  selected.contains(parameter.options[index]),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: index + 1 < parameter.options.length
                    ? _option(
                        parameter,
                        parameter.options[index + 1],
                        selected.contains(parameter.options[index + 1]),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _option(SurveyParameter parameter, String option, bool selected) {
    return Material(
      color: selected ? AppColors.creditFill : AppColors.surface,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        onTap: () => _toggle(parameter, option),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.buttonBorder,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                selected ? Icons.check_box : Icons.check_box_outline_blank,
                color: selected ? AppColors.primary : AppColors.body,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  option,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggle(SurveyParameter parameter, String option) {
    final List<String> current = List<String>.from(
      _multi[parameter.id] ?? const <String>[],
    );
    if (current.contains(option)) {
      current.remove(option);
    } else {
      current.add(option);
    }
    current.sort(
      (String a, String b) =>
          parameter.options.indexOf(a).compareTo(parameter.options.indexOf(b)),
    );
    setState(() => _multi[parameter.id] = current);
  }

  Widget _textField(SurveyParameter parameter) {
    final TextEditingController? controller = _texts[parameter.id];
    final bool filled = AppFieldStyle.hasText(controller?.text);
    final bool invalid =
        _showErrors && parameter.required && !_filled(parameter);
    return TextField(
      key: Key('survey-text-${parameter.id}'),
      controller: controller,
      minLines: 4,
      maxLines: 6,
      onChanged: (_) => setState(() {}),
      style: AppFieldStyle.textStyle(filled),
      decoration: AppFieldStyle.decoration(filled: filled).copyWith(
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppFieldStyle.radius),
          ),
          borderSide: BorderSide(
            color: invalid ? AppColors.priceDown : AppFieldStyle.edge,
          ),
        ),
      ),
    );
  }

  Widget _stepChip(
    SurveyForm form,
    SurveyParameter parameter,
    int step,
    bool current,
  ) {
    final bool answered = parameter.isConsent
        ? _consent.isNotEmpty
        : _filled(parameter);
    final bool invalid =
        _showErrors &&
        !current &&
        parameter.required &&
        !parameter.isConsent &&
        !_filled(parameter);
    final Color background = current
        ? AppColors.primary
        : invalid
        ? AppColors.highBadgeFill
        : answered
        ? AppColors.creditFill
        : AppColors.surface;
    final Color foreground = current
        ? AppColors.onFilled
        : invalid
        ? AppColors.priceDown
        : answered
        ? AppColors.primary
        : AppColors.textPrimary;
    final Color border = current
        ? AppColors.primary
        : invalid
        ? AppColors.priceDown
        : answered
        ? AppColors.primary
        : AppColors.buttonBorder;
    final String label = parameter.isConsent
        ? _typeLabel(parameter.type)
        : '${_questionNumber(form, step)}';
    return Material(
      color: background,
      shape: parameter.isConsent
          ? StadiumBorder(side: BorderSide(color: border))
          : CircleBorder(side: BorderSide(color: border)),
      child: InkWell(
        customBorder: parameter.isConsent
            ? const StadiumBorder()
            : const CircleBorder(),
        onTap: () => setState(() => _step = step),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: parameter.isConsent ? 14 : 0,
            vertical: 8,
          ),
          child: SizedBox(
            width: parameter.isConsent ? null : 20,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppText.listTitle.copyWith(
                fontSize: 14,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _questionNumber(SurveyForm form, int step) {
    return step - (form.consent == null ? 0 : 1) + 1;
  }

  Widget _choice({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? AppColors.creditFill : AppColors.surface,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.buttonBorder,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.listTitle.copyWith(
              fontSize: 14,
              color: selected ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _footerButton({
    required String label,
    required bool primary,
    required bool enabled,
    required VoidCallback onPressed,
    Key? buttonKey,
  }) {
    final Color background = primary
        ? (enabled ? AppColors.primary : AppColors.disabledFill)
        : AppColors.surface;
    final Color foreground = primary
        ? (enabled ? AppColors.onFilled : AppColors.textPrimary)
        : (enabled ? AppColors.textPrimary : AppColors.body);
    return Material(
      color: background,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        key: buttonKey,
        onTap: enabled ? onPressed : null,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: primary ? null : Border.all(color: AppColors.buttonBorder),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.listTitle.copyWith(fontSize: 15, color: foreground),
          ),
        ),
      ),
    );
  }

  Widget _banner({String? title, required String body}) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.highBadgeFill,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (title != null)
              Text(
                title,
                style: AppText.listTitle.copyWith(
                  fontSize: 15,
                  color: AppColors.error,
                ),
              ),
            Text(
              body,
              style: AppText.listSubtitle.copyWith(
                fontSize: 14,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(int answered, int total) {
    final int done = total == 0 ? 0 : answered.clamp(0, total);
    final int rest = total - done;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: SizedBox(
        height: 6,
        child: Row(
          children: <Widget>[
            if (done > 0)
              Expanded(
                flex: done,
                child: const ColoredBox(color: AppColors.primary),
              ),
            if (rest > 0 || total == 0)
              Expanded(
                flex: rest == 0 ? 1 : rest,
                child: const ColoredBox(color: AppColors.statusFill),
              ),
          ],
        ),
      ),
    );
  }

  Widget _meta(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: AppText.listSubtitle.copyWith(
              fontSize: 11,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: AppText.listTitle.copyWith(fontSize: 15)),
        ],
      ),
    );
  }

  Widget _chip(
    String label, {
    required Color foreground,
    required Color background,
    Color? border,
    bool dot = false,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (dot) ...<Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: foreground,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 7),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppText.listSubtitle.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

String _surveyFarmerId(RegistryFarmer farmer) =>
    farmer.regId.isNotEmpty ? farmer.regId : farmer.farmerId;

String _localDateTime(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${time.year.toString().padLeft(4, '0')}-${two(time.month)}-'
      '${two(time.day)} ${two(time.hour)}:${two(time.minute)}:'
      '${two(time.second)}';
}

String _farmerLabel(RegistryFarmer farmer) {
  final String id = farmer.regId.isEmpty ? farmer.farmerId : farmer.regId;
  final String place = farmer.kebele;
  final String name = farmer.name.isEmpty ? id : farmer.name;
  if (place.isEmpty) {
    return '$name ($id)';
  }
  return '$name ($id) — $place';
}

String _typeLabel(String type) {
  if (type.isEmpty) {
    return type;
  }
  return type[0].toUpperCase() + type.substring(1);
}

String _window(SurveyForm form) {
  final String open = _windowDay(form.windowOpen);
  final String close = _windowDay(form.windowClose);
  if (open.isEmpty) {
    return close;
  }
  if (close.isEmpty) {
    return open;
  }
  return '$open → $close';
}

String _windowDay(String raw) {
  if (RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(raw.trim())) {
    return assignmentDateLabel(raw);
  }
  return raw;
}

Color _statusColor(String status) {
  switch (status.trim().toLowerCase()) {
    case 'open':
      return AppColors.primary;
    case 'closing soon':
      return const Color(0xFFC2410C);
    default:
      return AppColors.body;
  }
}

String _statusLabel(AppLocalizations l10n, String status) {
  switch (status.trim().toLowerCase()) {
    case 'open':
      return l10n.surveyOpen;
    case 'closing soon':
      return l10n.surveyClosing;
    case 'closed':
      return l10n.surveyClosed;
    default:
      return status;
  }
}

String? _failureMessage(ApiResult result) {
  final Object? status = result.json?['status'];
  final bool failed = !result.ok || status == 'error';
  if (!failed) {
    return null;
  }
  final String? message = result.message;
  if (message != null && message.isNotEmpty) {
    return message;
  }
  final Object? jsonMessage = result.json?['message'];
  if (jsonMessage is String &&
      jsonMessage.trim().isNotEmpty &&
      jsonMessage.trim() != 'Success') {
    return jsonMessage.trim();
  }
  return 'The request could not be completed.';
}

String _clientOpId() {
  final Random random = Random();
  String block(int length) {
    return List<String>.generate(
      length,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
  }

  return 'rsp-${block(8)}-${block(4)}-${block(4)}-${block(4)}-${block(12)}';
}
