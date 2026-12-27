import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';

class _ListedCertificate {
  const _ListedCertificate({required this.title, required this.meta});

  final String title;
  final String meta;
}

class _SavedCertificate {
  const _SavedCertificate({required this.listed, required this.message});

  final _ListedCertificate listed;
  final String message;
}

/// Qualifications and certificates from the signed-in profile.
class DaQualificationsPage extends ConsumerStatefulWidget {
  const DaQualificationsPage({super.key, this.profile});

  final DaOwnProfile? profile;

  @override
  ConsumerState<DaQualificationsPage> createState() =>
      _DaQualificationsPageState();
}

class _DaQualificationsPageState extends ConsumerState<DaQualificationsPage> {
  final List<_ListedCertificate> _added = <_ListedCertificate>[];
  final List<DaProfileCertificate> _remote = <DaProfileCertificate>[];

  @override
  void initState() {
    super.initState();
    _loadCertificates();
  }

  Future<void> _loadCertificates() async {
    final String daId = widget.profile?.daId.trim() ?? '';
    if (daId.isEmpty) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(
        ref.read(apiClientProvider),
      ).profileCertificates(daId);
      if (!mounted || !result.ok) {
        return;
      }
      setState(() {
        _remote
          ..clear()
          ..addAll(profileCertificatesFromResponse(result.json));
      });
    } on Object {
      return;
    }
  }

  List<_ListedCertificate> _records(AppLocalizations l10n) {
    final List<_ListedCertificate> records = <_ListedCertificate>[];
    final Set<String> seen = <String>{};
    for (final DaQualification item
        in widget.profile?.qualifications ?? const <DaQualification>[]) {
      final String level = profileLabel(item.educationLevel);
      final String year = item.passoutYear == 0 ? '' : '${item.passoutYear}';
      final String meta = <String>[
        if (level.isNotEmpty) level,
        if (year.isNotEmpty) year,
      ].join(' · ');
      if (item.certificates.isEmpty) {
        if (level.isNotEmpty) {
          records.add(_ListedCertificate(title: level, meta: year));
        }
        continue;
      }
      for (final DaProfileCertificate certificate in item.certificates) {
        seen.add(
          certificate.documentId.isEmpty
              ? certificate.name
              : certificate.documentId,
        );
        records.add(
          _ListedCertificate(
            title: certificate.name,
            meta: meta.isEmpty ? l10n.profileCertificateName : meta,
          ),
        );
      }
    }
    for (final DaProfileCertificate certificate in _remote) {
      final String key = certificate.documentId.isEmpty
          ? certificate.name
          : certificate.documentId;
      if (!seen.add(key)) {
        continue;
      }
      records.add(
        _ListedCertificate(
          title: certificate.name,
          meta: l10n.profileCertificateName,
        ),
      );
    }
    records.addAll(_added);
    return records;
  }

  Future<void> _upload() async {
    final _SavedCertificate? created = await Navigator.of(context).push(
      MaterialPageRoute<_SavedCertificate>(
        builder: (_) => const DaUploadCertificatePage(),
      ),
    );
    if (created == null || !mounted) {
      return;
    }
    setState(() => _added.add(created.listed));
    final AppLocalizations l10n = AppLocalizations.of(context);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppSuccessPage(
          title: l10n.certificateAddedTitle,
          message: created.message.trim().isEmpty
              ? l10n.certificateAddedBody
              : created.message,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DaOwnProfile? profile = widget.profile;
    final String education = profileLabel(profile?.educationTier ?? '');
    final String specialisation = profileLabel(profile?.specialisation ?? '');
    final List<_ListedCertificate> records = _records(l10n);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.profileMine,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.greenBackground,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                              child: SizedBox.square(
                                dimension: 42,
                                child: Icon(
                                  Icons.school_outlined,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.profileQualifications,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.profileQualificationsBody,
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
                        const SizedBox(height: 14),
                        AppButton(
                          label: l10n.profileUploadCertificate,
                          leading: Icons.file_upload_outlined,
                          onPressed: _upload,
                        ),
                        const SizedBox(height: 14),
                        _FilledValue(
                          label: l10n.profileEducation,
                          value: education.isEmpty
                              ? l10n.profileSelect
                              : education,
                          filled: education.isNotEmpty,
                        ),
                        const SizedBox(height: 14),
                        _FilledValue(
                          label: l10n.profileSpecialisation,
                          value: specialisation.isEmpty
                              ? l10n.profileSelect
                              : specialisation,
                          filled: specialisation.isNotEmpty,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.profileCertificates,
                  style: AppText.listTitle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.profileCertificatesHint,
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 10),
                if (records.isEmpty)
                  Text(
                    l10n.profileNoCertificates,
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  )
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTone.card,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: Column(
                      children: <Widget>[
                        for (
                          var index = 0;
                          index < records.length;
                          index++
                        ) ...<Widget>[
                          if (index > 0)
                            const Divider(
                              height: 1,
                              color: AppColors.homeCardBorder,
                            ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.description_outlined,
                                  color: AppColors.outlinedLabel,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        records[index].title,
                                        style: AppText.listTitle.copyWith(
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (records[index]
                                          .meta
                                          .isNotEmpty) ...<Widget>[
                                        const SizedBox(height: 2),
                                        Text(
                                          records[index].meta,
                                          style: AppText.listSubtitle.copyWith(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ],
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
}

class DaUploadCertificatePage extends ConsumerStatefulWidget {
  const DaUploadCertificatePage({super.key});

  @override
  ConsumerState<DaUploadCertificatePage> createState() =>
      _DaUploadCertificatePageState();
}

class _DaUploadCertificatePageState
    extends ConsumerState<DaUploadCertificatePage> {
  bool _external = true;
  bool _saving = false;
  String _file = '';
  Uint8List? _bytes;
  final TextEditingController _name = TextEditingController();
  final TextEditingController _organisation = TextEditingController();
  final TextEditingController _reference = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String _type = '';
  bool _typeOpen = false;
  String _issued = '';
  String _expires = '';
  String _error = '';

  @override
  void dispose() {
    _name.dispose();
    _organisation.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const <String>['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (!mounted || file == null || file.name.trim().isEmpty) {
        return;
      }
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted || bytes.isEmpty) {
        return;
      }
      setState(() {
        _file = file.name.trim();
        _bytes = bytes;
      });
    } on Object {
      return;
    }
  }

  Future<void> _pickDate(bool issue) async {
    final DateTime today = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(today.year - 60),
      lastDate: DateTime(today.year + 20),
    );
    if (picked == null || !mounted) {
      return;
    }
    final String text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      if (issue) {
        _issued = text;
      } else {
        _expires = text;
      }
    });
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (_saving) {
      return;
    }
    final String name = _name.text.trim();
    final String level = profileEducationCode(_type);
    final int? year = profilePassoutYear(_issued);
    if (name.isEmpty ||
        _organisation.text.trim().isEmpty ||
        level.isEmpty ||
        year == null ||
        (_external && (_bytes == null || _bytes!.isEmpty))) {
      setState(() => _error = l10n.cancelRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    final String? failure = await _submit(l10n, name, level, year);
    if (!mounted) {
      return;
    }
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = failure;
      });
    }
  }

  /// Uploads the file, then asks for the education record to be added.
  Future<String?> _submit(
    AppLocalizations l10n,
    String name,
    String level,
    int year,
  ) async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return '';
    }
    if (account == null || account.token.isEmpty) {
      return l10n.tryAgainMoment;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return l10n.tryAgainMoment;
    }
    final String userId = registryUserId(account.serverBody);
    if (userId.isEmpty) {
      return l10n.tryAgainMoment;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    try {
      if (_external) {
        final ApiResult upload = await api.uploadProfileDocument(
          fileName: _file,
          bytes: _bytes!,
        );
        if (!mounted) {
          return '';
        }
        if (!upload.ok || daUploadedDocumentFromResponse(upload.json) == null) {
          return upload.message ?? l10n.tryAgainMoment;
        }
      }
      final ApiResult result = await api.submitProfileChange(
        profileAddChangeBody(
          userId: userId,
          clientOpId: newClientOpId(),
          section: 'Education records',
          property: 'record:new',
          value: <String, Object?>{
            'education_level': level,
            'passout_year': year,
          },
        ),
      );
      if (!mounted) {
        return '';
      }
      if (!result.ok) {
        return result.message ?? l10n.tryAgainMoment;
      }
      final String meta = <String>[
        _organisation.text.trim(),
        _issued,
      ].join(' · ');
      Navigator.of(context).pop(
        _SavedCertificate(
          listed: _ListedCertificate(title: name, meta: meta),
          message: profileResponseMessage(result.json),
        ),
      );
      return null;
    } on Object {
      return l10n.tryAgainMoment;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.profileQualifications,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Text(
                  l10n.profileUploadCertificate,
                  style: AppText.listTitle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _Tab(
                        label: l10n.profileExternalCertificate,
                        selected: _external,
                        onTap: () => setState(() => _external = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Tab(
                        label: l10n.profileAgrilearn,
                        selected: !_external,
                        onTap: () => setState(() => _external = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_external) ...<Widget>[
                  Text(
                    l10n.profileCertificateFile.toUpperCase(),
                    style: AppText.meta,
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickFile,
                    behavior: HitTestBehavior.opaque,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.greenBackground,
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                      child: SizedBox(
                        height: 96,
                        width: double.infinity,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(
                              Icons.file_upload_outlined,
                              color: AppColors.outlinedLabel,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _file.isEmpty ? l10n.profileUploadFile : _file,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                AppTextField(
                  label: l10n.profileCertificateName,
                  controller: _name,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.profileIssuingOrganisation,
                  controller: _organisation,
                ),
                const SizedBox(height: 14),
                AppSelectMenu(
                  label: l10n.profileCertificateType.toUpperCase(),
                  hint: l10n.profileSelect,
                  value: _type,
                  open: _typeOpen,
                  panelHint: l10n.profileSelect,
                  options: <AppSelectOption>[
                    AppSelectOption(
                      id: l10n.profileEducation,
                      label: l10n.profileEducation,
                    ),
                    const AppSelectOption(
                      id: 'Certificate',
                      label: 'Certificate',
                    ),
                    const AppSelectOption(id: 'Diploma', label: 'Diploma'),
                    const AppSelectOption(id: 'Degree', label: 'Degree'),
                  ],
                  selectedId: _type,
                  onOpen: () => setState(() => _typeOpen = !_typeOpen),
                  onSelect: (String value) => setState(() {
                    _type = value;
                    _typeOpen = false;
                  }),
                ),
                const SizedBox(height: 14),
                _FilledValue(
                  label: l10n.profileIssueDate,
                  value: _issued.isEmpty ? l10n.profileSelect : _issued,
                  filled: _issued.isNotEmpty,
                  onTap: () => _pickDate(true),
                ),
                const SizedBox(height: 14),
                _FilledValue(
                  label: l10n.profileExpiryDate,
                  value: _expires.isEmpty ? l10n.profileSelect : _expires,
                  filled: _expires.isNotEmpty,
                  onTap: () => _pickDate(false),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.profileReferenceId,
                  controller: _reference,
                ),
                const SizedBox(height: 14),
                AppTextField(label: l10n.profileNote, controller: _note),
                if (_error.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    _error,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.priceDown,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                AppButton(
                  label: _external ? l10n.submit : l10n.profileAddRecord,
                  onPressed: _saving ? null : () => _save(l10n),
                ),
                const SizedBox(height: AppButton.gap),
                AppButton.secondary(
                  label: l10n.cancel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilledValue extends StatelessWidget {
  const _FilledValue({
    required this.label,
    required this.value,
    required this.filled,
    this.onTap,
  });

  final String label;
  final String value;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: DecoratedBox(
            decoration: AppFieldStyle.box(filled),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      value,
                      style: AppFieldStyle.textStyle(filled, fontSize: 16),
                    ),
                  ),
                  if (onTap != null)
                    Icon(Icons.keyboard_arrow_down, color: AppFieldStyle.caret),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF3EFE4),
          borderRadius: const BorderRadius.all(Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.listTitle.copyWith(
              fontSize: 13,
              color: selected ? AppColors.onFilled : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
