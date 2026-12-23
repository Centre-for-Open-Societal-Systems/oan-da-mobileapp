import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_alert.dart';
import 'analyzing_screen.dart';
import '../data/image_source_service.dart';
import 'widgets/pest_widgets.dart';

/// Choose a photo, then post it for on-device identification.
class PestIdentifyPage extends ConsumerStatefulWidget {
  const PestIdentifyPage({super.key});

  @override
  ConsumerState<PestIdentifyPage> createState() => _PestIdentifyPageState();
}

class _PestIdentifyPageState extends ConsumerState<PestIdentifyPage>
    with WidgetsBindingObserver {
  Uint8List? _photo;
  bool _picking = false;
  bool _posted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recover();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _recover();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool ready = _photo != null;
    final String spoken = <String>[
      l10n.capturePhoto,
      l10n.takeClearPhoto,
      l10n.identifyPestHint,
      l10n.holdSteady,
      if (ready) l10n.postToIdentify,
      l10n.capture,
      l10n.uploadFromGallery,
    ].join('. ');

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            pestLightBar(title: l10n.capturePhoto, spoken: spoken),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: <Widget>[
                  const Center(
                    child: PestIconBadge(icon: Icons.photo_camera_outlined),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.takeClearPhoto,
                    textAlign: TextAlign.center,
                    style: AppText.welcome,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.identifyPestHint,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PestPhotoView(bytes: _photo),
                  const SizedBox(height: 14),
                  Text(
                    l10n.holdSteady,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: <Widget>[
                  if (ready) ...<Widget>[
                    AppButton(
                      label: l10n.postToIdentify,
                      onPressed: _picking ? null : _post,
                    ),
                    const SizedBox(height: AppButton.gap),
                  ],
                  AppButton(
                    label: l10n.capture,
                    trailing: Icons.photo_camera_outlined,
                    onPressed: _picking
                        ? null
                        : () => _pick(PestPhotoSource.camera),
                  ),
                  const SizedBox(height: AppButton.gap),
                  AppButton.secondary(
                    label: l10n.uploadFromGallery,
                    onPressed: _picking
                        ? null
                        : () => _pick(PestPhotoSource.gallery),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(PestPhotoSource source) async {
    _posted = false;
    setState(() => _picking = true);
    try {
      final Uint8List? bytes = await ref
          .read(pestPhotoPickerProvider)
          .pick(source);
      if (_apply(bytes)) {
        return;
      }
    } catch (error, stackTrace) {
      debugPrint('Pest photo pick failed: $error\n$stackTrace');
      final Uint8List? recovered = await ref
          .read(pestPhotoPickerProvider)
          .recover();
      if (_apply(recovered) || !mounted) {
        return;
      }
      await showAppErrorAlert(
        context,
        AppLocalizations.of(context).photoUnavailable,
      );
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  Future<void> _recover() async {
    final Uint8List? bytes = await ref.read(pestPhotoPickerProvider).recover();
    _apply(bytes);
  }

  bool _apply(Uint8List? bytes) {
    if (!mounted || bytes == null || bytes.isEmpty) {
      return false;
    }
    setState(() => _photo = bytes);
    _post();
    return true;
  }

  void _post() {
    final Uint8List? photo = _photo;
    if (photo == null || _posted) {
      return;
    }
    _posted = true;
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => PestAnalyzingPage(photo: photo),
          ),
        )
        .then((_) {
          _posted = false;
        });
  }
}
