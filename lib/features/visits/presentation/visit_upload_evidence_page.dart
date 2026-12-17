import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import 'visit_widgets.dart';

const int _maxBytes = 10 * 1024 * 1024;
const int _fileLimit = 10;
const List<String> _extensions = <String>['jpg', 'jpeg', 'png', 'pdf'];

class _EvidenceFile {
  const _EvidenceFile({
    required this.name,
    required this.sizeLabel,
    required this.ready,
  });

  final String name;
  final String sizeLabel;
  final bool ready;
}

/// Evidence picker opened from Upload Evidence on Visits.
class VisitUploadEvidencePage extends StatefulWidget {
  const VisitUploadEvidencePage({super.key});

  @override
  State<VisitUploadEvidencePage> createState() =>
      _VisitUploadEvidencePageState();
}

class _VisitUploadEvidencePageState extends State<VisitUploadEvidencePage> {
  final List<_EvidenceFile> _files = <_EvidenceFile>[];
  String _category = 'Crop';
  String _notice = '';

  int get _room {
    final int room = _fileLimit - _files.length;
    return room < 0 ? 0 : room;
  }

  Future<void> _pickCategory(AppLocalizations l10n) async {
    final List<(String, String)> options = <(String, String)>[
      (l10n.visitCategoryCrop, 'Crop'),
      (l10n.visitCategoryLand, 'Land'),
      (l10n.visitCategoryAnimal, 'Animal'),
      (l10n.visitCategoryDocument, 'Document'),
    ];
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final (String label, String value) in options)
                ListTile(
                  title: Text(label),
                  onTap: () => Navigator.of(context).pop(value),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _category = picked);
    }
  }

  String _categoryLabel(AppLocalizations l10n) {
    return switch (_category) {
      'Land' => l10n.visitCategoryLand,
      'Animal' => l10n.visitCategoryAnimal,
      'Document' => l10n.visitCategoryDocument,
      _ => l10n.visitCategoryCrop,
    };
  }

  Future<void> _pick() async {
    if (_room == 0) {
      return;
    }
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _extensions,
      );
      if (!mounted || file == null || file.name.trim().isEmpty) {
        return;
      }
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) {
        return;
      }
      final String name = file.name.trim();
      final String extension = name.contains('.')
          ? name.substring(name.lastIndexOf('.') + 1).toLowerCase()
          : '';
      if (!_extensions.contains(extension) || bytes.isEmpty) {
        setState(() => _notice = AppLocalizations.of(context).visitUpload);
        return;
      }
      setState(() {
        _notice = '';
        _files.add(
          _EvidenceFile(
            name: name,
            sizeLabel: _sizeLabel(bytes.length),
            ready: bytes.length <= _maxBytes,
          ),
        );
      });
    } on Object {
      return;
    }
  }

  void _upload() {
    if (_files.isEmpty) {
      return;
    }
    Navigator.of(context)
        .pop(_files.map((_EvidenceFile file) => file.name).join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievanceUploadTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('visit-upload-evidence-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.file_upload_outlined,
                                color: AppColors.visitGreen,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.grievanceUploadTitle,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.visitPhotos,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (_notice.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            _notice,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                              color: AppColors.priceDown,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.homeCardBorder,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.visitEvidenceCategory.toUpperCase(),
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 12,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _pickCategory(l10n),
                          behavior: HitTestBehavior.opaque,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(12),
                              ),
                              border: Border.all(
                                color: AppColors.homeCardBorder,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      _categoryLabel(l10n),
                                      style: AppText.listTitle.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    color: AppColors.fieldPlaceholder,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text.rich(
                          TextSpan(
                            text: l10n.grievanceEvidenceDocuments.toUpperCase(),
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 12,
                              letterSpacing: 0.3,
                            ),
                            children: const <InlineSpan>[
                              TextSpan(
                                text: ' *',
                                style: TextStyle(color: AppColors.priceDown),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Material(
                          color: AppColors.greenBackground,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                          child: InkWell(
                            onTap: _pick,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(12),
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              height: 118,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(
                                    Icons.file_upload_outlined,
                                    color: AppColors.visitGreen,
                                    size: 22,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.visitUpload,
                                    textAlign: TextAlign.center,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                      color: AppColors.visitGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.grievanceUploadRoom(_room),
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppTone.ink,
                          ),
                        ),
                        for (int index = 0; index < _files.length; index++)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.description_outlined,
                                    color: AppColors.visitGreen,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        _files[index].name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.listTitle.copyWith(
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (_files[index]
                                          .sizeLabel
                                          .isNotEmpty) ...<Widget>[
                                        const SizedBox(height: 2),
                                        Text(
                                          _files[index].sizeLabel,
                                          style: AppText.listSubtitle.copyWith(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  _files[index].ready
                                      ? Icons.check_circle
                                      : Icons.access_time,
                                  color: _files[index].ready
                                      ? AppColors.visitGreen
                                      : AppColors.warningAction,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _files.removeAt(index)),
                                  behavior: HitTestBehavior.opaque,
                                  child: Text(
                                    l10n.grievanceRemove,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 13,
                                      color: AppColors.priceDown,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 12),
                        AppButton(
                          label: l10n.grievanceUpload,
                          onPressed: _files.isEmpty ? null : _upload,
                        ),
                        const SizedBox(height: 12),
                        AppButton.secondary(
                          label: l10n.cancel,
                          onPressed: () => Navigator.of(context).pop(),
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
    );
  }
}

String _sizeLabel(int bytes) {
  if (bytes <= 0) {
    return '';
  }
  final double mb = bytes / (1024 * 1024);
  if (mb >= 0.1) {
    return '${mb.toStringAsFixed(1)} MB';
  }
  final double kb = bytes / 1024;
  if (kb >= 0.1) {
    return '${kb.toStringAsFixed(0)} KB';
  }
  return '$bytes B';
}
