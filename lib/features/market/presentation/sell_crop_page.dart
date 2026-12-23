import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/add_photo_well.dart';
import '../../pest_id/data/image_source_service.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/picker_field.dart';
import '../application/market_cart.dart';
import '../data/market_catalog.dart';
import 'select_crop_page.dart';
import 'select_marketplace_page.dart';

class SellCropPage extends ConsumerStatefulWidget {
  const SellCropPage({super.key});

  @override
  ConsumerState<SellCropPage> createState() => _SellCropPageState();
}

class _SellCropPageState extends ConsumerState<SellCropPage> {
  final TextEditingController _variety = TextEditingController();
  bool _varietyReady = false;
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _price = TextEditingController();
  String? _gradeId;
  String? _marketplaceId;
  Uint8List? _photo;
  bool _picking = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_varietyReady) {
      return;
    }
    _varietyReady = true;
    final AppLocalizations l10n = AppLocalizations.of(context);
    _variety.text = marketAmharic(l10n) ? 'ነጭ' : 'White';
  }

  @override
  void dispose() {
    _variety.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MarketGrade? grade = gradeById(_gradeId);
    final Marketplace? market = marketplaceById(_marketplaceId);
    final bool amharic = marketAmharic(l10n);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.sellCrop),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                PickerField(
                  label: l10n.cropField,
                  icon: Icons.shopping_cart_outlined,
                  hint: l10n.selectCropHint,
                  value: grade == null ? null : gradeTitle(l10n, grade),
                  onTap: () => _pickCrop(l10n),
                ),
                const SizedBox(height: 14),
                AppTextField(label: l10n.varietyGrade, controller: _variety),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.quantityQt,
                  controller: _quantity,
                  hint: l10n.hintQuantity,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.pricePerQt,
                  controller: _price,
                  hint: l10n.hintPrice,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                PickerField(
                  label: l10n.marketplaceField,
                  icon: Icons.location_on_outlined,
                  hint: l10n.selectMarketplaceHint,
                  value: market?.nameOf(amharic),
                  onTap: () => _pickMarket(),
                ),
                const SizedBox(height: 14),
                AddPhotoWell(
                  label: l10n.addPhotos,
                  background: AppColors.statusFill,
                  image: _photo,
                  onTap: _picking ? null : _choosePhoto,
                  clearLabel: l10n.removePhoto,
                  onClear: _photo == null
                      ? null
                      : () => setState(() => _photo = null),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: l10n.postListing,
                  onPressed: () => _post(l10n),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCrop(AppLocalizations l10n) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => SelectCropPage(selectedId: _gradeId),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    final MarketGrade? grade = gradeById(id);
    setState(() {
      _gradeId = id;
      if (grade != null) {
        _variety.text = grade.varietyOf(marketAmharic(l10n));
      }
    });
  }

  Future<void> _choosePhoto() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PestPhotoSource? source = await showModalBottomSheet<PestPhotoSource>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _PhotoChoice(
                  icon: Icons.photo_camera_outlined,
                  label: l10n.capture,
                  onTap: () {
                    Navigator.of(sheetContext).pop(PestPhotoSource.camera);
                  },
                ),
                _PhotoChoice(
                  icon: Icons.photo_library_outlined,
                  label: l10n.uploadFromGallery,
                  onTap: () {
                    Navigator.of(sheetContext).pop(PestPhotoSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    if (source == null || !mounted) {
      return;
    }
    setState(() => _picking = true);
    try {
      final Uint8List? bytes = await ref
          .read(pestPhotoPickerProvider)
          .pick(source);
      if (!mounted || bytes == null || bytes.isEmpty) {
        return;
      }
      setState(() => _photo = bytes);
    } catch (error, stackTrace) {
      debugPrint('Listing photo pick failed: $error\n$stackTrace');
      if (!mounted) {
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

  Future<void> _pickMarket() async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => SelectMarketplacePage(selectedId: _marketplaceId),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _marketplaceId = id);
  }

  Future<void> _post(AppLocalizations l10n) async {
    final MarketGrade? grade = gradeById(_gradeId);
    if (grade == null || _marketplaceId == null) {
      return;
    }
    final int? quantity = int.tryParse(_quantity.text.trim());
    final int? price = int.tryParse(_price.text.replaceAll(',', '').trim());
    if (quantity == null || quantity <= 0 || price == null || price <= 0) {
      return;
    }
    final String variety = _variety.text.trim().isEmpty
        ? grade.varietyOf(marketAmharic(l10n))
        : _variety.text.trim();
    final String crop = gradeTitle(l10n, grade).split(' — ').first;
    final String? photo = _photo == null ? null : base64Encode(_photo!);
    final Future<void> saved = ref
        .read(marketCartProvider.notifier)
        .add(
          title: '$crop — $variety',
          quantity: quantity,
          price: price,
          marketplaceId: _marketplaceId,
          photoBase64: photo,
        );
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
    await saved;
  }
}

class _PhotoChoice extends StatelessWidget {
  const _PhotoChoice({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: <Widget>[
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 12),
              Text(label, style: AppText.listTitle),
            ],
          ),
        ),
      ),
    );
  }
}
