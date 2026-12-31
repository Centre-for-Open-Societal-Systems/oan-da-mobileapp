import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../da/data/da_services.dart';
import 'farmer_profile_avatar.dart';

/// Opens the single-farmer picker over an already loaded list.
Future<RegistryFarmer?> pickOneFarmer(
  BuildContext context, {
  required List<RegistryFarmer> farmers,
  String Function(RegistryFarmer farmer)? badgeOf,
  bool Function(RegistryFarmer farmer)? enabledOf,
}) {
  return Navigator.of(context).push<RegistryFarmer>(
    MaterialPageRoute<RegistryFarmer>(
      builder: (_) => FarmerPickerPage.single(
        farmers: farmers,
        badgeOf: badgeOf,
        enabledOf: enabledOf,
      ),
    ),
  );
}

String _defaultKey(RegistryFarmer farmer) {
  return farmer.regId.isNotEmpty ? farmer.regId : farmer.farmerId;
}

String _defaultLine(RegistryFarmer farmer) {
  final String id = farmer.regId.trim().isNotEmpty
      ? farmer.regId.trim()
      : farmer.farmerId.trim();
  final String phone = displayFarmerPhone(farmer.phone);
  return <String>[
    id,
    phone,
  ].where((String part) => part.isNotEmpty).join(' · ');
}

/// [query] is trimmed and lower case.
bool _defaultMatches(RegistryFarmer farmer, String query) {
  final String haystack = <String>[
    farmer.name,
    farmer.regId,
    farmer.farmerId,
    farmer.phone,
    displayFarmerPhone(farmer.phone),
  ].join(' ').toLowerCase();
  return haystack.contains(query);
}

/// Full-screen searchable farmer list.
///
/// Multi-select returns the chosen keys as a `Set<String>` on Apply.
/// [FarmerPickerPage.single] returns the tapped [RegistryFarmer] at once.
/// Cancel returns null in both modes.
class FarmerPickerPage extends StatefulWidget {
  const FarmerPickerPage({
    super.key,
    required this.farmers,
    this.selected = const <String>{},
    this.keyOf = _defaultKey,
    this.lineOf = _defaultLine,
    this.matches = _defaultMatches,
    this.searchController,
    this.onSearchChanged,
    this.loading = false,
    this.emptyText,
    this.pageKey = const Key('farmer-picker'),
    this.searchKey,
    this.limit,
    this.limitLabel,
  }) : single = false,
       badgeOf = null,
       enabledOf = null;

  const FarmerPickerPage.single({
    super.key,
    required this.farmers,
    this.lineOf = _defaultLine,
    this.matches = _defaultMatches,
    this.searchController,
    this.onSearchChanged,
    this.loading = false,
    this.emptyText,
    this.pageKey = const Key('farmer-picker'),
    this.searchKey,
    this.badgeOf,
    this.enabledOf,
  }) : single = true,
       selected = const <String>{},
       keyOf = _defaultKey,
       limit = null,
       limitLabel = null;

  final List<RegistryFarmer> farmers;
  final bool single;
  final Set<String> selected;
  final String Function(RegistryFarmer farmer) keyOf;
  final String Function(RegistryFarmer farmer) lineOf;

  /// Local filter. The query is trimmed and lower case.
  final bool Function(RegistryFarmer farmer, String query) matches;

  /// Owned by the caller when given.
  final TextEditingController? searchController;

  /// When set, the caller searches and [farmers] is shown unfiltered.
  final ValueChanged<String>? onSearchChanged;
  final bool loading;
  final String? emptyText;
  final Key pageKey;
  final Key? searchKey;

  /// Most farmers that can be chosen in multi-select.
  final int? limit;
  final String Function(int count, int limit)? limitLabel;
  final String Function(RegistryFarmer farmer)? badgeOf;
  final bool Function(RegistryFarmer farmer)? enabledOf;

  @override
  State<FarmerPickerPage> createState() => _FarmerPickerPageState();
}

class _FarmerPickerPageState extends State<FarmerPickerPage> {
  late final Set<String> _draft = Set<String>.of(widget.selected);
  late final TextEditingController _search =
      widget.searchController ?? TextEditingController();
  bool _closing = false;

  @override
  void dispose() {
    if (widget.searchController == null) {
      _search.dispose();
    }
    super.dispose();
  }

  void _onSearch(String value) {
    final ValueChanged<String>? remote = widget.onSearchChanged;
    if (remote != null) {
      remote(value);
      return;
    }
    setState(() {});
  }

  List<RegistryFarmer> get _visible {
    final String query = _search.text.trim().toLowerCase();
    if (widget.onSearchChanged != null || query.isEmpty) {
      return widget.farmers;
    }
    return widget.farmers
        .where((RegistryFarmer farmer) => widget.matches(farmer, query))
        .toList();
  }

  bool get _full {
    final int? limit = widget.limit;
    return limit != null && _draft.length >= limit;
  }

  void _selectAll(bool selected) {
    setState(() {
      final int? limit = widget.limit;
      if (limit == null) {
        _draft.clear();
        if (selected) {
          _draft.addAll(widget.farmers.map(widget.keyOf));
        }
        return;
      }
      if (!selected) {
        _draft.clear();
        return;
      }
      // Keep the farmers already chosen and fill up to the limit.
      for (final RegistryFarmer farmer in widget.farmers) {
        if (_draft.length >= limit) {
          break;
        }
        final String key = widget.keyOf(farmer);
        if (key.isNotEmpty) {
          _draft.add(key);
        }
      }
    });
  }

  void _toggle(RegistryFarmer farmer) {
    final String key = widget.keyOf(farmer);
    if (_draft.contains(key)) {
      setState(() => _draft.remove(key));
      return;
    }
    if (widget.limit != null && (_full || key.isEmpty)) {
      return;
    }
    setState(() => _draft.add(key));
  }

  void _close([Object? result]) {
    // A second tap during the closing animation must not pop the caller.
    if (_closing) {
      return;
    }
    _closing = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<RegistryFarmer> farmers = _visible;
    final bool all =
        widget.farmers.isNotEmpty &&
        (_full ||
            widget.farmers.every(
              (RegistryFarmer farmer) => _draft.contains(widget.keyOf(farmer)),
            ));
    final int? limit = widget.limit;
    final String Function(int count, int limit)? limitLabel = widget.limitLabel;
    return Scaffold(
      key: widget.pageKey,
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: ListenableBuilder(
                listenable: _search,
                builder: (BuildContext context, Widget? _) {
                  final bool filled = AppFieldStyle.hasText(_search.text);
                  return TextField(
                    key: widget.searchKey,
                    controller: _search,
                    onChanged: _onSearch,
                    style: AppFieldStyle.textStyle(filled),
                    decoration: AppFieldStyle.decoration(
                      filled: filled,
                      hintText: l10n.farmersSearchHint,
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppFieldStyle.ink(filled),
                      ),
                      suffixIcon: SearchClearButton(
                        controller: _search,
                        onCleared: () => _onSearch(''),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  );
                },
              ),
            ),
            if (!widget.single)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: <Widget>[
                    AppCheckbox(
                      value: all,
                      onChanged: widget.farmers.isEmpty
                          ? null
                          : (bool value) => _selectAll(value),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: widget.farmers.isEmpty
                            ? null
                            : () => _selectAll(!all),
                        child: Text(
                          l10n.beneficiariesSelectAll,
                          style: AppText.listTitle.copyWith(fontSize: 15),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(_draft.clear),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          l10n.beneficiariesClearAll,
                          style: AppText.listTitle.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.priceDown,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (limit != null && limitLabel != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  limitLabel(_draft.length, limit),
                  style: AppText.listSubtitle.copyWith(fontSize: 12),
                ),
              ),
            Expanded(
              child: widget.loading
                  ? const Center(child: CircularProgressIndicator())
                  : farmers.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                          child: Text(
                            widget.emptyText ?? l10n.cropFarmersEmpty,
                            style: AppText.listSubtitle,
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      itemCount: farmers.length,
                      itemBuilder: (BuildContext context, int index) {
                        final RegistryFarmer farmer = farmers[index];
                        final bool enabled =
                            widget.enabledOf?.call(farmer) ?? true;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _FarmerPickCard(
                            farmer: farmer,
                            checkbox: !widget.single,
                            selected:
                                !widget.single &&
                                _draft.contains(widget.keyOf(farmer)),
                            line: widget.lineOf(farmer),
                            badge: widget.badgeOf?.call(farmer) ?? '',
                            onTap: !enabled
                                ? null
                                : widget.single
                                ? () => _close(farmer)
                                : () => _toggle(farmer),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: AppButtonPair(
                primary: widget.single
                    ? null
                    : AppButton(
                        label: l10n.beneficiariesApply,
                        onPressed: () => _close(_draft),
                      ),
                secondary: AppButton.secondary(
                  label: l10n.planCancel,
                  onPressed: _close,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmerPickCard extends StatelessWidget {
  const _FarmerPickCard({
    required this.farmer,
    required this.checkbox,
    required this.selected,
    required this.line,
    required this.badge,
    required this.onTap,
  });

  final RegistryFarmer farmer;
  final bool checkbox;
  final bool selected;
  final String line;
  final String badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? tap = onTap;
    final Widget card = Material(
      color: AppTone.card,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: InkWell(
        onTap: tap,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              children: <Widget>[
                if (checkbox) ...<Widget>[
                  AppCheckbox(
                    value: selected,
                    onChanged: tap == null ? null : (_) => tap(),
                  ),
                  const SizedBox(width: 10),
                ],
                FarmerProfileAvatar.of(
                  farmer,
                  imageKey: const Key('farmer-picker-photo'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        farmer.name.isEmpty && !checkbox
                            ? _defaultKey(farmer)
                            : farmer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listTitle.copyWith(fontSize: 15),
                      ),
                      if (line.isNotEmpty)
                        Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listSubtitle.copyWith(fontSize: 13),
                        ),
                    ],
                  ),
                ),
                if (badge.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.statusFill,
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        badge,
                        style: AppText.listSubtitle.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (tap == null) {
      return Semantics(
        enabled: false,
        child: Opacity(opacity: 0.55, child: card),
      );
    }
    return card;
  }
}
