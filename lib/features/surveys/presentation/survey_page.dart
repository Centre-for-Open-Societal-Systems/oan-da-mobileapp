import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import 'survey_collect_page.dart';

/// Survey list for the signed-in agent.
class SurveyPage extends ConsumerStatefulWidget {
  const SurveyPage({super.key});

  @override
  ConsumerState<SurveyPage> createState() => _SurveyPageState();
}

class _SurveyPageState extends ConsumerState<SurveyPage> {
  final TextEditingController _search = TextEditingController();
  List<DaSurvey> _surveys = const <DaSurvey>[];
  int _farmerTotal = 0;
  int? _open;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _loading = false);
      }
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
        api.surveysAll(),
        api.farmers(searchText: 'FR-', page: 1, pageSize: 1),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        _farmerTotal = farmersTotalFromResponse(results[1].json);
        if (results[0].ok) {
          _surveys = surveysFromResponse(results[0].json);
          _open = null;
        }
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _refresh() async {
    if (!mounted) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .surveysAll();
      if (mounted && result.ok) {
        setState(() => _surveys = surveysFromResponse(result.json));
      }
    } on Object {
      // Keep the list already shown.
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<DaSurvey> shown = <DaSurvey>[
      for (final DaSurvey survey in _surveys)
        if (_matches(survey, query)) survey,
    ];
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? AppColors.darkPage : AppColors.screenBackground,
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.survey,
            backgroundColor: AppTone.card,
            foregroundColor: AppTone.ink,
            showReadScreen: false,
          ),
          Expanded(
            child: ListView(
              key: const Key('survey-list'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                _SurveySearch(
                  controller: _search,
                  hint: l10n.surveySearch,
                  onChanged: (_) => setState(() => _open = null),
                ),
                const SizedBox(height: 14),
                if (_loading)
                  const ListShimmer(key: Key('survey-shimmer'), rows: 4)
                else if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: Text(
                      l10n.surveyEmpty,
                      textAlign: TextAlign.center,
                      style: AppText.listSubtitle.copyWith(fontSize: 14),
                    ),
                  )
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: Column(
                      children: <Widget>[
                        for (int index = 0; index < shown.length; index++)
                          _SurveyRow(
                            survey: shown[index],
                            open: _open == index,
                            divider: index > 0,
                            farmerTotal: _farmerTotal,
                            onSubmitted: _refresh,
                            onToggle: () => setState(() {
                              _open = _open == index ? null : index;
                            }),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _matches(DaSurvey survey, String query) {
    if (query.isEmpty) {
      return true;
    }
    final String haystack = <String>[
      survey.name,
      survey.status,
      survey.type,
      survey.templateVersion,
      survey.windowOpen,
      survey.windowClose,
      ...survey.languages,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }
}

class _SurveySearch extends StatelessWidget {
  const _SurveySearch({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final bool filled = AppFieldStyle.hasText(controller.text);
        return TextField(
          controller: controller,
          onChanged: onChanged,
          style: AppFieldStyle.textStyle(filled, fontSize: 14),
          decoration: AppFieldStyle.decoration(
            filled: filled,
            hintText: hint,
            prefixIcon: Icon(
              Icons.search,
              color: AppFieldStyle.ink(filled),
              size: 20,
            ),
            suffixIcon: filled
                ? SearchClearButton(
                    controller: controller,
                    onCleared: () => onChanged(''),
                  )
                : Icon(Icons.tune, color: AppFieldStyle.caret, size: 20),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 48,
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 48,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        );
      },
    );
  }
}

class _SurveyRow extends StatelessWidget {
  const _SurveyRow({
    required this.survey,
    required this.open,
    required this.divider,
    required this.farmerTotal,
    required this.onToggle,
    required this.onSubmitted,
  });

  final VoidCallback onSubmitted;

  final DaSurvey survey;
  final bool open;
  final bool divider;
  final int farmerTotal;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String subtitle = _subtitle(l10n);
    final Color statusColor = _statusColor(survey.status);
    return Column(
      children: <Widget>[
        if (divider)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(height: 1, color: AppColors.buttonBorder),
          ),
        GestureDetector(
          onTap: onToggle,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        survey.name,
                        style: AppText.listTitle.copyWith(
                          fontSize: 16,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (survey.status.isNotEmpty)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(20),
                          ),
                          border: Border.all(color: statusColor),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            _statusLabel(l10n, survey.status),
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        subtitle,
                        style: AppText.listSubtitle.copyWith(
                          fontSize: 13,
                          color: AppColors.body,
                        ),
                      ),
                    ),
                    Icon(
                      open ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.body,
                      size: 22,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.statusFill,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
                child: Column(
                  children: <Widget>[
                    _Line(label: l10n.surveyWindow, value: _window(survey)),
                    _Line(
                      label: l10n.surveyLanguage,
                      value: survey.languages.join(' · '),
                    ),
                    _Line(
                      label: l10n.surveyResponses,
                      value: l10n.surveyResponsesOf(
                        survey.collected,
                        survey.targetFarmers,
                      ),
                    ),
                    _Line(
                      label: l10n.surveyAction,
                      value: l10n.surveyCollect,
                      valueColor: AppColors.primary,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SurveyCollectPage(
                              surveyId: survey.id,
                              farmerTotal: farmerTotal,
                              onSubmitted: onSubmitted,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _subtitle(AppLocalizations l10n) {
    final String template = survey.templateVersion.isEmpty
        ? ''
        : l10n.surveyTemplate(survey.templateVersion);
    if (survey.type.isEmpty) {
      return template;
    }
    if (template.isEmpty) {
      return survey.type;
    }
    return '${survey.type} · $template';
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget valueText = Text(
      value,
      textAlign: TextAlign.end,
      style: AppText.listTitle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: valueColor ?? AppColors.textPrimary,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: AppText.listSubtitle.copyWith(
              fontSize: 11,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
              color: AppColors.body,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: onTap == null
                ? valueText
                : GestureDetector(
                    onTap: onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: valueText,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

String _window(DaSurvey survey) {
  final String open = _windowDay(survey.windowOpen);
  final String close = _windowDay(survey.windowClose);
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
    case 'closed':
      return AppColors.body;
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
