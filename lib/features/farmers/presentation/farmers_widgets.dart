import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../da/data/da_services.dart';

class FarmerStatCard extends StatelessWidget {
  const FarmerStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(color: color, child: const SizedBox(width: 4)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              label,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Icon(icon, color: color, size: 22),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        value,
                        style: AppText.listTitle.copyWith(fontSize: 26),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FarmerSearchBar extends StatelessWidget {
  const FarmerSearchBar({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onDownload,
    this.onFilter,
    this.filterAsset,
    this.showFilter = true,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  /// Shown beside the filter icon on the farmer list and the visit list.
  final VoidCallback? onDownload;

  /// Opens the list filters. The tune icon stays visible when [showFilter] is set.
  final VoidCallback? onFilter;

  /// Replaces the tune icon. Model farmer uses [AppImages.modelFarmerFilter].
  final String? filterAsset;

  /// Hides the filter icon. Agent assignment leaves this off.
  final bool showFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: ListenableBuilder(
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
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 40,
                  ),
                  suffixIcon: SearchClearButton(
                    controller: controller,
                    onCleared: () => onChanged(''),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              );
            },
          ),
        ),
        if (showFilter) ...<Widget>[
          const SizedBox(width: 8),
          GestureDetector(
            key: const Key('farmer-search-filter'),
            onTap: onFilter,
            behavior: HitTestBehavior.opaque,
            child: filterAsset == null
                ? const Icon(Icons.tune, color: AppColors.body, size: 22)
                : SvgPicture.asset(
                    filterAsset!,
                    width: 22,
                    height: 22,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
          ),
        ],
        if (onDownload != null) ...<Widget>[
          const SizedBox(width: 8),
          GestureDetector(
            key: const Key('list-download'),
            onTap: onDownload,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.download_outlined,
                color: AppColors.body,
                size: 22,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class FarmerRosterRow extends StatelessWidget {
  const FarmerRosterRow({
    super.key,
    required this.farmer,
    this.divider = false,
  });

  final RegistryFarmer farmer;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final String place = <String>[
      farmer.kebele,
      farmer.woreda,
    ].where((String part) => part.isNotEmpty).join(', ');
    final String detail = <String>[
      farmer.regId,
      place,
      farmer.phone,
    ].where((String part) => part.isNotEmpty).join(' · ');
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? const Border(top: BorderSide(color: AppColors.buttonBorder))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.creditFill,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: Text(
                    farmer.initials,
                    style: AppText.listTitle.copyWith(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    farmer.name,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                  if (detail.isNotEmpty)
                    Text(
                      detail,
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FarmerMenuTile extends StatelessWidget {
  const FarmerMenuTile({
    super.key,
    required this.asset,
    required this.label,
    required this.onTap,
  });

  final String asset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.greenBackground,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(child: _glyph()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: AppText.listTitle.copyWith(fontSize: 16),
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.body, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _glyph() {
    const double size = 28;
    if (asset.endsWith('.svg')) {
      return SvgPicture.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    }
    return Image.asset(asset, width: size, height: size, fit: BoxFit.contain);
  }
}
