import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';

/// Package choices sent as `beneficiary_segment`.
class BeneficiaryPackage {
  const BeneficiaryPackage({
    required this.id,
    required this.name,
    this.title = '',
    this.shortDesc = '',
    this.eligibility = '',
  });

  final String id;
  final String name;
  final String title;
  final String shortDesc;
  final String eligibility;
}

List<BeneficiaryPackage> beneficiaryPackages(AppLocalizations l10n) {
  return <BeneficiaryPackage>[
    BeneficiaryPackage(
      id: 'BS-00001',
      name: l10n.beneficiariesSubsidyTitle,
      title: l10n.beneficiariesSubsidyTitle,
      shortDesc: l10n.beneficiariesSubsidyBody,
    ),
    BeneficiaryPackage(
      id: 'BS-00002',
      name: l10n.beneficiariesCreditTitle,
      title: l10n.beneficiariesCreditTitle,
      shortDesc: l10n.beneficiariesCreditBody,
    ),
    BeneficiaryPackage(
      id: 'BS-00003',
      name: l10n.beneficiariesDroughtTitle,
      title: l10n.beneficiariesDroughtTitle,
      shortDesc: l10n.beneficiariesDroughtBody,
    ),
    BeneficiaryPackage(
      id: 'BS-00004',
      name: l10n.beneficiariesWomenTitle,
      title: l10n.beneficiariesWomenTitle,
      shortDesc: l10n.beneficiariesWomenBody,
    ),
  ];
}

bool _sameFarmer(RegistryFarmer left, RegistryFarmer right) {
  final String leftRecord = modelFarmerRecordId(left);
  final String rightRecord = modelFarmerRecordId(right);
  if (leftRecord.isNotEmpty && leftRecord == rightRecord) {
    return true;
  }
  if (left.farmerId.isNotEmpty && left.farmerId == right.farmerId) {
    return true;
  }
  if (left.regId.isNotEmpty && left.regId == right.regId) {
    return true;
  }
  return false;
}

/// Package eligibility lines, one checkbox each.
List<String> modelFarmerCriteriaLines(String eligibility) {
  return <String>[
    for (final String line in eligibility.split(RegExp(r'\r?\n')))
      if (line.trim().isNotEmpty) line.trim(),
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
  const AddBeneficiaryPage({
    super.key,
    this.initialFarmers = const <RegistryFarmer>[],
  });

  /// Farmers already chosen on My farmers. Empty means the agent picks them.
  final List<RegistryFarmer> initialFarmers;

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
    _farmers = List<RegistryFarmer>.from(widget.initialFarmers);
    for (final RegistryFarmer farmer in widget.initialFarmers) {
      _remember(farmer);
    }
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
        _segment ??= _packages.isEmpty ? null : _packages.first.id;
      });
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.farmersAll(searchText: 'FR-', pageSize: 500),
        api.beneficiarySegments(),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        if (results[0].ok) {
          final List<RegistryFarmer> loaded = <RegistryFarmer>[
            for (final RegistryFarmer farmer in farmersFromResponse(
              results[0].json,
            ))
              if (modelFarmerRecordId(farmer).isNotEmpty) farmer,
          ];
          _farmers = <RegistryFarmer>[
            ...loaded,
            for (final RegistryFarmer farmer in widget.initialFarmers)
              if (!loaded.any(
                (RegistryFarmer item) => _sameFarmer(item, farmer),
              ))
                farmer,
          ];
          _selected
            ..clear()
            ..addAll(<String>[
              for (final RegistryFarmer farmer in _farmers)
                if (widget.initialFarmers.any(
                      (RegistryFarmer item) => _sameFarmer(item, farmer),
                    ) ||
                    _chosen(farmer))
                  _key(farmer),
            ]);
        }
        if (results[1].ok) {
          _packages = <BeneficiaryPackage>[
            for (final BeneficiarySegment segment
                in beneficiarySegmentsFromResponse(results[1].json))
              BeneficiaryPackage(
                id: segment.name,
                name: segment.title.trim().isEmpty
                    ? segment.name
                    : segment.title,
                title: segment.title,
                shortDesc: segment.shortDesc,
                eligibility: segment.eligibility,
              ),
          ];
        }
        if (_packages.isEmpty) {
          _packages = beneficiaryPackages(AppLocalizations.of(context));
        }
        _segment ??= _packages.isEmpty ? null : _packages.first.id;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _packages = beneficiaryPackages(AppLocalizations.of(context));
        _segment ??= _packages.isEmpty ? null : _packages.first.id;
      });
    }
  }

  BeneficiaryPackage? get _chosenPackage {
    final String? id = _segment;
    if (id == null) {
      return null;
    }
    for (final BeneficiaryPackage package in _packages) {
      if (package.id == id || package.name == id) {
        return package;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? packageName = _segment == null
        ? null
        : _packageTitle(l10n, _segment!);
    final BeneficiaryPackage? chosen = _chosenPackage;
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
                        _DropField(
                          label: l10n.beneficiariesFarmerField,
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
                        if (chosen != null) ...<Widget>[
                          const SizedBox(height: 12),
                          _PackagePreview(package: chosen),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          l10n.farmersPackageRecord,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: l10n.beneficiariesAddAction,
                          onPressed: _saving ? null : _add,
                        ),
                        const SizedBox(height: AppButton.gap),
                        AppButton.secondary(
                          label: l10n.planCancel,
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
        if (_chosen(farmer))
          AddedBeneficiary(
            farmer: farmer,
            segment: packageName,
            segmentId: segment,
          ),
    ];
    if (added.isEmpty) {
      return;
    }
    final String? confirmed = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => ConfirmModelFarmerEligibilityPage(
          farmers: <RegistryFarmer>[
            for (final AddedBeneficiary item in added) item.farmer,
          ],
          packageName: packageName,
          criteria: _chosenPackage?.eligibility ?? '',
        ),
      ),
    );
    if (!mounted || confirmed == null) {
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
          confirmedCriteria: confirmed,
        );
        if (!mounted) {
          return;
        }
        if (!result.ok) {
          setState(() => _saving = false);
          await showAppErrorAlert(context, result.message ?? '');
          return;
        }
        final String? message = farmerBeneficiaryMessage(result.json);
        final List<String> skipped = skippedBeneficiaryIds(result.json);
        if (message != null && skipped.isNotEmpty) {
          await showAppErrorAlert(context, message);
          if (!mounted) {
            return;
          }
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
    final List<RegistryFarmer> chosen = <RegistryFarmer>[
      for (final RegistryFarmer farmer in _farmers)
        if (_chosen(farmer)) farmer,
    ];
    if (chosen.isEmpty) {
      return l10n.beneficiariesSelectFarmers;
    }
    if (widget.initialFarmers.isEmpty &&
        chosen.length == _farmers.length &&
        _farmers.isNotEmpty) {
      return l10n.beneficiariesAllFarmers;
    }
    if (chosen.length == 1) {
      return chosen.single.name;
    }
    return l10n.beneficiariesFarmersChosen(chosen.length);
  }

  void _remember(RegistryFarmer farmer) {
    _selected.add(_key(farmer));
  }

  bool _chosen(RegistryFarmer farmer) {
    return _selected.contains(_key(farmer)) ||
        (farmer.farmerId.isNotEmpty && _selected.contains(farmer.farmerId)) ||
        (farmer.regId.isNotEmpty && _selected.contains(farmer.regId)) ||
        (modelFarmerRecordId(farmer).isNotEmpty &&
            _selected.contains(modelFarmerRecordId(farmer)));
  }

  String _key(RegistryFarmer farmer) {
    final String record = modelFarmerRecordId(farmer);
    if (record.isNotEmpty) {
      return record;
    }
    return farmer.farmerId.isNotEmpty ? farmer.farmerId : farmer.regId;
  }

  Future<void> _pickFarmers() async {
    final Set<String>? chosen = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute<Set<String>>(
        builder: (_) =>
            SelectModelFarmersPage(farmers: _farmers, selected: _selected),
      ),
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

class _PackagePreview extends StatelessWidget {
  const _PackagePreview({required this.package});

  final BeneficiaryPackage package;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = package.title.trim().isEmpty
        ? l10n.beneficiariesNoPackageInfo
        : package.title.trim();
    final String description = package.shortDesc.trim().isEmpty
        ? l10n.beneficiariesNoPackageInfo
        : package.shortDesc.trim();
    final String criteria = package.eligibility.trim();
    final bool missingCriteria = criteria.isEmpty;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.eco_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: AppText.listTitle.copyWith(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Text(
                description,
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              missingCriteria ? l10n.beneficiariesNoCriteria : criteria,
              style: AppText.listSubtitle.copyWith(
                fontSize: 13,
                height: 1.35,
                color: missingCriteria ? AppColors.priceDown : AppTone.ink,
              ),
            ),
          ],
        ),
      ),
    );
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
            text: label.toUpperCase(),
            style: AppText.listTitle.copyWith(
              fontSize: 12,
              letterSpacing: 0.4,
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
            text: label.toUpperCase(),
            style: AppText.listTitle.copyWith(
              fontSize: 12,
              letterSpacing: 0.4,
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
        AppSelectMenu(
          key: const Key('add-package-field'),
          label: '',
          hint: hint,
          value: filled ? value : '',
          open: open,
          panelHint: hint,
          options: <AppSelectOption>[
            for (final BeneficiaryPackage package in packages)
              AppSelectOption(id: package.id, label: package.name),
          ],
          selectedId: selectedId,
          onOpen: onOpen,
          onSelect: onSelect,
        ),
      ],
    );
  }
}

/// Full-screen farmer multi-select opened from Add model farmer.
class SelectModelFarmersPage extends StatefulWidget {
  const SelectModelFarmersPage({
    super.key,
    required this.farmers,
    required this.selected,
  });

  final List<RegistryFarmer> farmers;
  final Set<String> selected;

  @override
  State<SelectModelFarmersPage> createState() => _SelectModelFarmersPageState();
}

class _SelectModelFarmersPageState extends State<SelectModelFarmersPage> {
  late final Set<String> _draft = Set<String>.of(widget.selected);
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _key(RegistryFarmer farmer) {
    final String record = modelFarmerRecordId(farmer);
    if (record.isNotEmpty) {
      return record;
    }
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
    return Scaffold(
      key: const Key('model-farmer-picker'),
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
                      suffixIcon: SearchClearButton(
                        controller: _search,
                        onCleared: () => setState(() {}),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: <Widget>[
                  _CheckBox(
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                children: <Widget>[
                  if (farmers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                      child: Text(
                        l10n.beneficiariesFarmerHint,
                        style: AppText.listSubtitle,
                      ),
                    ),
                  for (final RegistryFarmer farmer in farmers) ...<Widget>[
                    _FarmerPickCard(
                      farmer: farmer,
                      selected: _draft.contains(_key(farmer)),
                      line: _optionLine(farmer),
                      onToggle: () =>
                          _toggle(farmer, !_draft.contains(_key(farmer))),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppButton(
                    label: l10n.beneficiariesApply,
                    onPressed: () => Navigator.of(context).pop(_draft),
                  ),
                  const SizedBox(height: AppButton.gap),
                  AppButton.secondary(
                    label: l10n.planCancel,
                    onPressed: () => Navigator.of(context).pop(),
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

class _FarmerPickCard extends StatelessWidget {
  const _FarmerPickCard({
    required this.farmer,
    required this.selected,
    required this.line,
    required this.onToggle,
  });

  final RegistryFarmer farmer;
  final bool selected;
  final String line;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTone.card,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: InkWell(
        onTap: onToggle,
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
                _CheckBox(value: selected, onChanged: (_) => onToggle()),
                const SizedBox(width: 10),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Center(
                      child: Text(
                        farmer.initials,
                        style: AppText.listTitle.copyWith(
                          color: AppColors.onFilled,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen eligibility check shown before a model farmer is added.
class ConfirmModelFarmerEligibilityPage extends StatefulWidget {
  const ConfirmModelFarmerEligibilityPage({
    super.key,
    required this.farmers,
    required this.packageName,
    required this.criteria,
  });

  final List<RegistryFarmer> farmers;
  final String packageName;
  final String criteria;

  @override
  State<ConfirmModelFarmerEligibilityPage> createState() =>
      _ConfirmModelFarmerEligibilityPageState();
}

class _ConfirmModelFarmerEligibilityPageState
    extends State<ConfirmModelFarmerEligibilityPage> {
  late final List<String> _criteria = modelFarmerCriteriaLines(widget.criteria);
  late final List<bool> _ticked = List<bool>.filled(_criteria.length, false);
  int _index = 0;

  bool get _ready => _criteria.isEmpty || _ticked.every((bool value) => value);

  RegistryFarmer get _farmer => widget.farmers[_index];

  String get _farmerId {
    final String record = modelFarmerRecordId(_farmer);
    if (record.isNotEmpty) {
      return record;
    }
    if (_farmer.farmerId.isNotEmpty) {
      return _farmer.farmerId;
    }
    return _farmer.regId;
  }

  void _toggle(int index) {
    setState(() => _ticked[index] = !_ticked[index]);
  }

  void _confirm() {
    if (!_ready) {
      return;
    }
    if (_index + 1 < widget.farmers.length) {
      setState(() {
        _index += 1;
        for (int i = 0; i < _ticked.length; i++) {
          _ticked[i] = false;
        }
      });
      return;
    }
    Navigator.of(context).pop(_criteria.join('\n'));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('confirm-eligibility'),
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.beneficiariesConfirmEligibility,
            showReadScreen: false,
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                Text(
                  l10n.beneficiariesFarmerOf(
                    widget.packageName,
                    _index + 1,
                    widget.farmers.length,
                  ),
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 16),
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
                          _farmer.name,
                          style: AppText.listTitle.copyWith(fontSize: 18),
                        ),
                        if (_farmerId.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            _farmerId,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (_criteria.isEmpty)
                          Text(
                            l10n.beneficiariesNoCriteria,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                              color: AppColors.priceDown,
                            ),
                          )
                        else ...<Widget>[
                          Text(
                            l10n.beneficiariesTickCriteria,
                            style: AppText.listSubtitle.copyWith(fontSize: 14),
                          ),
                          const SizedBox(height: 12),
                          for (
                            int i = 0;
                            i < _criteria.length;
                            i++
                          ) ...<Widget>[
                            GestureDetector(
                              key: Key('eligibility-criterion-$i'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _toggle(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    _CheckBox(
                                      value: _ticked[i],
                                      onChanged: null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _criteria[i],
                                        style: AppText.listTitle.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppButton(
                  key: const Key('eligibility-confirm'),
                  label: l10n.beneficiariesConfirmAndAdd,
                  onPressed: _ready ? _confirm : null,
                ),
                const SizedBox(height: AppButton.gap),
                AppButton.secondary(
                  key: const Key('eligibility-cancel'),
                  label: l10n.planCancel,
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

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: value ? AppColors.primary : AppColors.toggleOff,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        child: SizedBox.square(
          dimension: 22,
          child: value
              ? const Icon(Icons.check, size: 16, color: AppColors.onFilled)
              : null,
        ),
      ),
    );
  }
}
