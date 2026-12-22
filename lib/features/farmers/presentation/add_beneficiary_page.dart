import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';

/// Package choices sent as `beneficiary_segment`.
class BeneficiaryPackage {
  const BeneficiaryPackage({required this.id, required this.name});

  final String id;
  final String name;
}

List<BeneficiaryPackage> beneficiaryPackages(AppLocalizations l10n) {
  return <BeneficiaryPackage>[
    BeneficiaryPackage(id: 'BS-00001', name: l10n.beneficiariesSubsidyTitle),
    BeneficiaryPackage(id: 'BS-00002', name: l10n.beneficiariesCreditTitle),
    BeneficiaryPackage(id: 'BS-00003', name: l10n.beneficiariesDroughtTitle),
    BeneficiaryPackage(id: 'BS-00004', name: l10n.beneficiariesWomenTitle),
  ];
}

String beneficiaryPackageName(AppLocalizations l10n, String value) {
  for (final BeneficiaryPackage package in beneficiaryPackages(l10n)) {
    if (package.id == value || package.name == value) {
      return package.name;
    }
  }
  return value;
}

/// A farmer enrolled in one package from the add screen.
class AddedBeneficiary {
  const AddedBeneficiary({
    required this.farmer,
    required this.segment,
    this.segmentId = '',
    this.addedBy = '',
    this.linked = '',
  });

  final RegistryFarmer farmer;
  final String segment;
  final String segmentId;
  final String addedBy;
  final String linked;
}

/// Enrol linked farmers in a segment. Add keeps the choice on the list.
class AddBeneficiaryPage extends ConsumerStatefulWidget {
  const AddBeneficiaryPage({super.key});

  @override
  ConsumerState<AddBeneficiaryPage> createState() => _AddBeneficiaryPageState();
}

class _AddBeneficiaryPageState extends ConsumerState<AddBeneficiaryPage> {
  List<RegistryFarmer> _farmers = const <RegistryFarmer>[];
  List<BeneficiaryPackage> _packages = const <BeneficiaryPackage>[];
  final Set<String> _selected = <String>{};
  String? _segment;
  bool _packageOpen = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return;
    }
    final bool online =
        account != null &&
        account.token.isNotEmpty &&
        await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (!online) {
      setState(() {
        _packages = beneficiaryPackages(AppLocalizations.of(context));
      });
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.farmers(searchText: 'FR-', page: 1, pageSize: 500),
        api.beneficiarySegments(),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        if (results[0].ok) {
          _farmers = farmersFromResponse(results[0].json);
        }
        if (results[1].ok) {
          _packages = <BeneficiaryPackage>[
            for (final BeneficiarySegment segment
                in beneficiarySegmentsFromResponse(results[1].json))
              BeneficiaryPackage(id: segment.name, name: segment.title),
          ];
        }
        if (_packages.isEmpty) {
          _packages = beneficiaryPackages(AppLocalizations.of(context));
        }
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _packages = beneficiaryPackages(AppLocalizations.of(context));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? packageName = _segment == null
        ? null
        : _packageTitle(l10n, _segment!);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.beneficiariesAdd, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('add-beneficiary-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.beneficiariesAddSubtitle,
                          style: AppText.listSubtitle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        _DropField(
                          label: l10n.beneficiariesFarmer,
                          value: _farmerLabel(l10n),
                          chosen: _selected.isNotEmpty,
                          onTap: _pickFarmers,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.beneficiariesFarmerHint,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _PackageMenu(
                          label: l10n.beneficiariesSegment,
                          hint: l10n.beneficiariesSelectSegment,
                          value: packageName ?? '',
                          open: _packageOpen,
                          packages: _packages,
                          selectedId: _segment ?? '',
                          onOpen: () =>
                              setState(() => _packageOpen = !_packageOpen),
                          onSelect: (String id) {
                            setState(() {
                              _segment = id.isEmpty ? null : id;
                              _packageOpen = false;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.beneficiariesSegmentHint,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.planCancel,
                                filled: false,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.beneficiariesAddAction,
                                onPressed: _add,
                              ),
                            ),
                          ],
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

  Future<void> _add() async {
    final String? segment = _segment;
    if (_selected.isEmpty || segment == null || _saving) {
      return;
    }
    final String packageName = _packageTitle(
      AppLocalizations.of(context),
      segment,
    );
    final List<AddedBeneficiary> added = <AddedBeneficiary>[
      for (final RegistryFarmer farmer in _farmers)
        if (_selected.contains(_key(farmer)))
          AddedBeneficiary(farmer: farmer, segment: packageName),
    ];
    if (added.isEmpty) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (online && account != null && account.token.isNotEmpty) {
      setState(() => _saving = true);
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      try {
        final ApiResult result = await api.addModelFarmers(
          farmers: <RegistryFarmer>[
            for (final AddedBeneficiary item in added) item.farmer,
          ],
          segment: segment,
        );
        if (!mounted) {
          return;
        }
        if (!result.ok) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(result.message ?? '')));
          return;
        }
      } on Object {
        if (!mounted) {
          return;
        }
        setState(() => _saving = false);
        return;
      }
    }
    if (!mounted || !Navigator.of(context).canPop()) {
      return;
    }
    Navigator.of(context).pop(added);
  }

  String _packageTitle(AppLocalizations l10n, String id) {
    for (final BeneficiaryPackage package in _packages) {
      if (package.id == id || package.name == id) {
        return package.name;
      }
    }
    return beneficiaryPackageName(l10n, id);
  }

  String _farmerLabel(AppLocalizations l10n) {
    if (_selected.isEmpty) {
      return l10n.beneficiariesSelectFarmers;
    }
    if (_selected.length == _farmers.length && _farmers.isNotEmpty) {
      return l10n.beneficiariesAllFarmers;
    }
    if (_selected.length == 1) {
      for (final RegistryFarmer farmer in _farmers) {
        if (_key(farmer) == _selected.single) {
          return farmer.name;
        }
      }
    }
    return l10n.beneficiariesFarmersChosen(_selected.length);
  }

  String _key(RegistryFarmer farmer) {
    return farmer.farmerId.isNotEmpty ? farmer.farmerId : farmer.regId;
  }

  Future<void> _pickFarmers() async {
    final Set<String>? chosen = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return _FarmerSheet(farmers: _farmers, selected: _selected);
      },
    );
    if (!mounted || chosen == null) {
      return;
    }
    setState(() {
      _selected
        ..clear()
        ..addAll(chosen);
    });
  }
}

class _DropField extends StatelessWidget {
  const _DropField({
    required this.label,
    required this.value,
    required this.chosen,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: label,
            style: AppText.listTitle.copyWith(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
            children: const <InlineSpan>[
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.priceDown),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: DecoratedBox(
              decoration: AppFieldStyle.box(chosen),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFieldStyle.textStyle(chosen),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: AppFieldStyle.caret,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PackageMenu extends StatelessWidget {
  const _PackageMenu({
    required this.label,
    required this.hint,
    required this.value,
    required this.open,
    required this.packages,
    required this.selectedId,
    required this.onOpen,
    required this.onSelect,
  });

  final String label;
  final String hint;
  final String value;
  final bool open;
  final List<BeneficiaryPackage> packages;
  final String selectedId;
  final VoidCallback onOpen;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final bool filled = value.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: label,
            style: AppText.listTitle.copyWith(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
            children: const <InlineSpan>[
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.priceDown),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: AppFieldStyle.box(filled).copyWith(
            border: Border.all(
              color: open ? AppColors.visitGreen : AppFieldStyle.edge,
              width: open ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: <Widget>[
              GestureDetector(
                onTap: onOpen,
                behavior: HitTestBehavior.opaque,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            filled ? value : hint,
                            style: AppFieldStyle.textStyle(filled),
                          ),
                        ),
                        Icon(
                          open
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppFieldStyle.caret,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (open)
                for (final BeneficiaryPackage package in packages)
                  GestureDetector(
                    onTap: () => onSelect(package.id),
                    behavior: HitTestBehavior.opaque,
                    child: ColoredBox(
                      color: package.id == selectedId
                          ? AppColors.greenBackground
                          : AppColors.surface,
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Text(
                            package.name,
                            style: AppText.listTitle.copyWith(
                              fontSize: 15,
                              fontWeight: package.id == selectedId
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: package.id == selectedId
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FarmerSheet extends StatefulWidget {
  const _FarmerSheet({required this.farmers, required this.selected});

  final List<RegistryFarmer> farmers;
  final Set<String> selected;

  @override
  State<_FarmerSheet> createState() => _FarmerSheetState();
}

class _FarmerSheetState extends State<_FarmerSheet> {
  late final Set<String> _draft = Set<String>.of(widget.selected);
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _key(RegistryFarmer farmer) {
    return farmer.farmerId.isNotEmpty ? farmer.farmerId : farmer.regId;
  }

  String _optionLine(RegistryFarmer farmer) {
    final String phone = displayFarmerPhone(farmer.phone);
    if (farmer.regId.isEmpty) {
      return phone;
    }
    if (phone.isEmpty) {
      return farmer.regId;
    }
    return '${farmer.regId} · $phone';
  }

  List<RegistryFarmer> get _visible {
    final String query = _search.text.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.farmers;
    }
    return widget.farmers.where((RegistryFarmer farmer) {
      final String haystack = <String>[
        farmer.name,
        farmer.regId,
        farmer.farmerId,
        farmer.phone,
        displayFarmerPhone(farmer.phone),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  void _selectAll(bool selected) {
    setState(() {
      _draft.clear();
      if (selected) {
        _draft.addAll(widget.farmers.map(_key));
      }
    });
  }

  void _toggle(RegistryFarmer farmer, bool selected) {
    setState(() {
      final String key = _key(farmer);
      if (selected) {
        _draft.add(key);
      } else {
        _draft.remove(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<RegistryFarmer> farmers = _visible;
    final bool all =
        widget.farmers.isNotEmpty &&
        widget.farmers.every(
          (RegistryFarmer farmer) => _draft.contains(_key(farmer)),
        );
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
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
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    style: AppFieldStyle.textStyle(filled),
                    decoration: AppFieldStyle.decoration(
                      filled: filled,
                      hintText: l10n.farmersSearchHint,
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppFieldStyle.ink(filled),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 8, 0),
              child: Row(
                children: <Widget>[
                  Checkbox(
                    value: all,
                    activeColor: AppColors.primary,
                    onChanged: widget.farmers.isEmpty
                        ? null
                        : (bool? value) => _selectAll(value ?? false),
                  ),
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
                      padding: const EdgeInsets.symmetric(horizontal: 8),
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
            const Divider(height: 1),
            Expanded(
              child: ListView(
                children: <Widget>[
                  if (farmers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Text(
                        l10n.beneficiariesFarmerHint,
                        style: AppText.listSubtitle,
                      ),
                    ),
                  for (final RegistryFarmer farmer in farmers)
                    InkWell(
                      onTap: () =>
                          _toggle(farmer, !_draft.contains(_key(farmer))),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
                        child: Row(
                          children: <Widget>[
                            Checkbox(
                              value: _draft.contains(_key(farmer)),
                              activeColor: AppColors.primary,
                              onChanged: (bool? value) =>
                                  _toggle(farmer, value ?? false),
                            ),
                            DecoratedBox(
                              decoration: const BoxDecoration(
                                color: Color(0xFFF3F4F6),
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
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (_optionLine(farmer).isNotEmpty)
                                    Text(
                                      _optionLine(farmer),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.listSubtitle.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: VisitActionButton(
                label: l10n.beneficiariesApply,
                onPressed: () => Navigator.of(context).pop(_draft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
