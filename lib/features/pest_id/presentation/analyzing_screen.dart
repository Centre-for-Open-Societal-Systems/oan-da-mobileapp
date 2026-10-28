import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/notice_banner.dart';
import '../application/pest_id_providers.dart';
import '../data/pest_classifier_service.dart';
import 'result_screen.dart';
import 'widgets/pest_widgets.dart';

/// Runs the on-device match, then opens the result.
class PestAnalyzingPage extends ConsumerStatefulWidget {
  const PestAnalyzingPage({super.key, required this.photo});

  final Uint8List photo;

  @override
  ConsumerState<PestAnalyzingPage> createState() => _PestAnalyzingPageState();
}

class _PestAnalyzingPageState extends ConsumerState<PestAnalyzingPage> {
  PestPrediction? _result;
  bool _unmatched = false;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _run();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String matching = l10n.matchingClasses(OnDevicePestModel.classes.length);
    final String spoken = <String>[
      l10n.identifying,
      l10n.analyzingImage,
      if (_unmatched) l10n.pestNotIdentified else matching,
      l10n.onDeviceModel,
      l10n.pestKeepOpen,
      _unmatched ? l10n.pestTryAnotherPhoto : l10n.viewResult,
    ].join('. ');

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            pestLightBar(title: l10n.identifying, spoken: spoken),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: <Widget>[
                  PestPhotoView(bytes: widget.photo),
                  const SizedBox(height: 28),
                  const Center(child: PestIconBadge(icon: Icons.search)),
                  const SizedBox(height: 16),
                  Text(
                    l10n.analyzingImage,
                    textAlign: TextAlign.center,
                    style: AppText.welcome,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _unmatched ? l10n.pestNotIdentified : matching,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.onDeviceModel,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.info_outline,
                      label: l10n.pestKeepOpen,
                      background: AppColors.greenBackground,
                      foreground: AppColors.toggleOnEnd,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: AppButton(
                label: _unmatched ? l10n.pestTryAnotherPhoto : l10n.viewResult,
                onPressed: _unmatched
                    ? () => Navigator.of(context).maybePop()
                    : _result == null
                    ? null
                    : _openResult,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _run() async {
    if (!mounted) {
      return;
    }
    setState(() {
      _result = null;
      _unmatched = false;
    });
    final PestPrediction result = await ref
        .read(pestClassifierProvider)
        .identify(
          widget.photo,
          languageCode: Localizations.localeOf(context).languageCode,
        );
    if (!mounted) {
      return;
    }
    if (result.confidencePercent < 50) {
      setState(() => _unmatched = true);
      return;
    }
    setState(() => _result = result);
    _openResult();
  }

  void _openResult() {
    final PestPrediction? result = _result;
    if (result == null || _opened || !mounted) {
      return;
    }
    _opened = true;
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => PestResultPage(result: result, photo: widget.photo),
          ),
        )
        .then((_) {
          _opened = false;
        });
  }
}
