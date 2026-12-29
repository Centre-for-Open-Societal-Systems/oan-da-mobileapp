import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/client_header.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/option_row.dart';
import '../../../core/widgets/picker_field.dart';
import '../../../core/widgets/status_pill.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../data/consent_api.dart';
import '../data/consent_form_picker.dart';
import 'credit_information_page.dart';

class ConsentDetailsPage extends ConsumerStatefulWidget {
  const ConsentDetailsPage({
    super.key,
    required this.consentRequest,
    required this.productId,
    this.applicantName = '',
    this.applicantPhone = '',
    this.faydaId = '',
    this.farmerImage = '',
  });

  final String consentRequest;
  final String productId;
  final String applicantName;
  final String applicantPhone;
  final String faydaId;

  /// `profile_image_url` from the farmer search, when the API sent one.
  final String farmerImage;

  @override
  ConsumerState<ConsentDetailsPage> createState() => _ConsentDetailsPageState();
}

class _ConsentDetailsPageState extends ConsumerState<ConsentDetailsPage> {
  List<ConsentReason> _reasons = const <ConsentReason>[];
  List<ConsentField> _fields = const <ConsentField>[];
  final Set<int> _selectedFields = <int>{};
  int? _reasonId;
  String _type = 'specific';
  String _duration = 'month1';
  ConsentFormFile? _form;
  bool _busy = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final ConsentApi api = ConsentApi(ref.read(apiClientProvider));
    final ApiResult reasonsResult = await api.reasons();
    final ApiResult fieldsResult = await api.allowedFields();
    if (!mounted) {
      return;
    }
    final List<ConsentReason> reasons = reasonsFromConsent(reasonsResult.json);
    final List<ConsentField> fields = fieldsFromConsent(fieldsResult.json);
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() {
      _loading = false;
      _reasons = reasons;
      _fields = fields;
      _selectedFields
        ..clear()
        ..addAll(fields.map((ConsentField field) => field.id));
      _error = reasons.isEmpty || fields.isEmpty
          ? (reasonsResult.message ??
                fieldsResult.message ??
                l10n.consentRequestFailed)
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ConsentReason? reason = _selectedReason;
    final bool ready =
        reason != null && _selectedFields.isNotEmpty && _form != null && !_busy;
    return BusyOverlay(
      busy: _loading || _busy,
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            LightAppBar(title: l10n.consentDetails),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTone.card,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.shield_outlined,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.consentDetails,
                                  style: AppText.section,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _ApplicantRow(
                            l10n: l10n,
                            name: widget.applicantName,
                            phone: widget.applicantPhone,
                            faydaId: widget.faydaId,
                            image: widget.farmerImage,
                          ),
                          const SizedBox(height: 16),
                          PickerField(
                            label: l10n.consentReason,
                            hint: l10n.selectReason,
                            value: reason?.name,
                            trailing: Icons.keyboard_arrow_down,
                            onTap: _reasons.isEmpty ? null : _pickReason,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.consentType.toUpperCase(),
                            style: AppText.meta,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              _OutlineChoice(
                                label: l10n.specificConsent,
                                selected: _type == 'specific',
                                onTap: () => setState(() => _type = 'specific'),
                              ),
                              _OutlineChoice(
                                label: l10n.baselineConsent,
                                selected: _type == 'baseline',
                                onTap: () => setState(() => _type = 'baseline'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.consentDuration.toUpperCase(),
                            style: AppText.meta,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              for (final String id in consentDurations)
                                _OutlineChoice(
                                  label: consentDurationLabel(l10n, id),
                                  selected: _duration == id,
                                  onTap: () => setState(() => _duration = id),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.uploadConsentForm.toUpperCase(),
                            style: AppText.meta,
                          ),
                          const SizedBox(height: 8),
                          _EvidenceWell(
                            label: _form == null
                                ? l10n.attachEvidence
                                : _form!.name,
                            attached: _form != null,
                            onTap: _busy ? () {} : _pickPdf,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.permittedRegistryFields.toUpperCase(),
                            style: AppText.meta,
                          ),
                          const SizedBox(height: 8),
                          for (final ConsentField field in _fields) ...<Widget>[
                            _CreditAccessRow(
                              label: field.name,
                              value: _selectedFields.contains(field.id),
                              onChanged: (bool value) {
                                setState(() {
                                  if (value) {
                                    _selectedFields.add(field.id);
                                  } else {
                                    _selectedFields.remove(field.id);
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (_error != null) ...<Widget>[
                            const SizedBox(height: 8),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 12,
                                height: 1.2,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          AppButton(
                            label: l10n.confirmSubmitConsent,
                            onPressed: ready ? _submit : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ConsentReason? get _selectedReason {
    for (final ConsentReason reason in _reasons) {
      if (reason.id == _reasonId) {
        return reason;
      }
    }
    return null;
  }

  Future<void> _pickReason() async {
    final int? id = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (_) =>
            ConsentReasonPage(reasons: _reasons, selectedId: _reasonId),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _reasonId = id);
  }

  Future<void> _pickPdf() async {
    final ConsentFormFile? file = await ref
        .read(consentFormPickerProvider)
        .pickPdf();
    if (!mounted || file == null) {
      return;
    }
    setState(() {
      _form = file;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ConsentReason? reason = _selectedReason;
    final ConsentFormFile? form = _form;
    if (reason == null || form == null || _selectedFields.isEmpty) {
      setState(() => _error = l10n.pdfRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final ConsentApi api = ConsentApi(ref.read(apiClientProvider));
    await ref
        .read(accountStoreProvider)
        .keepSession(await api.refreshSession());
    final ApiResult result = await api.submitConsent(
      consentRequest: widget.consentRequest,
      consentType: _type,
      consentReasonId: reason.id,
      validityMonths: consentValidityMonths(_duration),
      filename: form.name,
      fileBase64: base64Encode(form.bytes),
      allowedFieldIds: _selectedFields.toList()..sort(),
    );
    if (!mounted) {
      return;
    }
    if (!result.ok || !consentSubmitted(result.json)) {
      setState(() {
        _busy = false;
        _error = result.message ?? l10n.consentRequestFailed;
      });
      return;
    }
    setState(() => _busy = false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreditInformationPage(productId: widget.productId),
      ),
    );
  }
}

const List<String> consentDurations = <String>[
  'month1',
  'month2',
  'month6',
  'year1',
];

String consentDurationLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'month2' => l10n.duration2Month,
    'month6' => l10n.duration6Month,
    'year1' => l10n.duration1Year,
    _ => l10n.duration1Month,
  };
}

class ConsentReasonPage extends StatelessWidget {
  const ConsentReasonPage({
    super.key,
    required this.reasons,
    required this.selectedId,
  });

  final List<ConsentReason> reasons;
  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.consentReason),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                for (final ConsentReason reason in reasons) ...<Widget>[
                  OptionRow(
                    title: reason.name,
                    subtitle: reason.description.isEmpty
                        ? null
                        : reason.description,
                    selected: reason.id == selectedId,
                    bordered: reason.id != selectedId,
                    onTap: () => Navigator.of(context).pop(reason.id),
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

class _ApplicantRow extends StatelessWidget {
  const _ApplicantRow({
    required this.l10n,
    required this.name,
    required this.phone,
    required this.faydaId,
    required this.image,
  });

  final AppLocalizations l10n;
  final String name;
  final String phone;
  final String faydaId;
  final String image;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _avatar(image),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                name.trim().isEmpty ? l10n.consentApplicantName : name.trim(),
                style: AppText.listTitle,
              ),
              const SizedBox(height: 2),
              Text(
                '${l10n.faydaId}: ${faydaId.trim().isEmpty ? l10n.faydaIdValue : faydaId.trim()}',
                style: AppText.listSubtitle,
              ),
              Text(
                phone.trim().isEmpty
                    ? l10n.consentApplicantPhoneLine
                    : '${l10n.fieldPhone}: ${phone.trim()}',
                style: AppText.listSubtitle,
              ),
            ],
          ),
        ),
        StatusPill(
          label: l10n.reviewApplicant,
          background: AppColors.greenBackground,
          foreground: AppColors.toggleOnEnd,
        ),
      ],
    );
  }
}

Widget _avatar(String image) {
  const Widget person = DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.greenBackground,
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(
      dimension: 48,
      child: Icon(Icons.person, color: AppColors.primary, size: 26),
    ),
  );
  final String raw = image.trim();
  if (raw.isEmpty) {
    return person;
  }
  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    return ClipOval(
      child: Image.network(
        raw,
        headers: ClientHeader.forUrl(raw),
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
          return person;
        },
      ),
    );
  }
  final String payload = raw.contains(',') ? raw.split(',').last : raw;
  try {
    final Uint8List bytes = base64Decode(payload);
    if (bytes.isEmpty) {
      return person;
    }
    return ClipOval(
      child: Image.memory(
        bytes,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
          return person;
        },
      ),
    );
  } on FormatException {
    return person;
  }
}

class _OutlineChoice extends StatelessWidget {
  const _OutlineChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? AppColors.primary : AppTone.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.buttonBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontFamilyFallback: AppTheme.fontFamilyFallback,
                color: foreground,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EvidenceWell extends StatelessWidget {
  const _EvidenceWell({
    required this.label,
    required this.attached,
    required this.onTap,
  });

  final String label;
  final bool attached;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.statusFill,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 120,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  attached
                      ? Icons.check_circle_outline
                      : Icons.cloud_upload_outlined,
                  color: AppColors.body,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(label, style: AppText.listSubtitle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreditAccessRow extends StatelessWidget {
  const _CreditAccessRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: <Widget>[
            Checkbox(
              value: value,
              activeColor: AppColors.buttonFill,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              onChanged: (bool? next) => onChanged(next ?? false),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(!value),
                child: Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
