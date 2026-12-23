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
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/farmers_widgets.dart';
import '../../visits/presentation/visit_export_sheet.dart';
import '../../visits/presentation/visit_widgets.dart';
import '../data/team_export.dart';
import 'advisor_detail_page.dart';

const Color _badgeBlue = Color(0xFF1D4ED8);

/// Colleague list opened from My teams. Advisors stays a separate directory.
class MyTeamPage extends ConsumerStatefulWidget {
  const MyTeamPage({super.key, this.shareExport});

  final Future<void> Function(String filename, List<int> bytes)? shareExport;

  @override
  ConsumerState<MyTeamPage> createState() => _MyTeamPageState();
}

class _MyTeamPageState extends ConsumerState<MyTeamPage> {
  final TextEditingController _search = TextEditingController();
  List<DaExpert> _experts = const <DaExpert>[];
  String _supervisor = '';
  bool _loading = true;
  int? _open;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .myTeamAll(limit: 50);
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(() => _loading = false);
        return;
      }
      final DaTeamDirectory directory = teamDirectoryFromResponse(result.json);
      setState(() {
        _experts = <DaExpert>[
          for (final DaTeamAgent agent in directory.agents) _member(agent),
        ];
        _supervisor = directory.supervisorName;
        _open = null;
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _export(List<DaExpert> people) {
    return shareDirectory(
      context,
      people: people,
      baseName: 'team-members',
      shareExport: widget.shareExport,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<DaExpert> shown = <DaExpert>[
      for (final DaExpert expert in _experts)
        if (query.isEmpty ||
            expert.fullName.toLowerCase().contains(query) ||
            expert.daId.toLowerCase().contains(query) ||
            expert.specialisation.toLowerCase().contains(query) ||
            expert.phone.toLowerCase().contains(query) ||
            expert.email.toLowerCase().contains(query) ||
            expert.region.toLowerCase().contains(query) ||
            expert.zone.toLowerCase().contains(query) ||
            expert.woreda.toLowerCase().contains(query) ||
            expert.kebele.toLowerCase().contains(query))
          expert,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.teamTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('my-team-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                AppButton(
                  label: l10n.teamAdvisors,
                  leading: Icons.groups_outlined,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AdvisorsPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                FarmerSearchBar(
                  controller: _search,
                  hint: l10n.farmersSearchHint,
                  onChanged: (_) => setState(() => _open = null),
                  onDownload: () => _export(shown),
                ),
                if (_supervisor.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: visitCardDecoration(),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.farmersWoredaSupervisor,
                            style: AppText.listSubtitle.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _supervisor,
                            style: AppText.listTitle.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (_loading)
                  const ListShimmer(key: Key('my-team-shimmer'), rows: 4)
                else if (shown.isEmpty)
                  DecoratedBox(
                    decoration: visitCardDecoration(),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 36, 20, 36),
                      child: Column(
                        children: <Widget>[
                          const Icon(
                            Icons.add_card_outlined,
                            color: AppColors.body,
                            size: 36,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.teamEmptyTitle,
                            textAlign: TextAlign.center,
                            style: AppText.listTitle.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.teamEmptyBody,
                            textAlign: TextAlign.center,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  DecoratedBox(
                    decoration: visitCardDecoration(),
                    child: Column(
                      children: <Widget>[
                        for (int index = 0; index < shown.length; index++)
                          _ExpertRow(
                            expert: shown[index],
                            open: _open == index,
                            divider: index > 0,
                            onToggle: () => setState(() {
                              _open = _open == index ? null : index;
                            }),
                          ),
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

class _ExpertRow extends StatelessWidget {
  const _ExpertRow({
    required this.expert,
    required this.open,
    required this.divider,
    required this.onToggle,
  });

  final DaExpert expert;
  final bool open;
  final bool divider;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String phone = displayFarmerPhone(expert.phone);
    final String status = expert.activeStatus.toLowerCase() == 'active'
        ? l10n.teamActive
        : expert.activeStatus;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? const Border(top: BorderSide(color: AppColors.buttonBorder))
            : null,
      ),
      child: Column(
        children: <Widget>[
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          expert.fullName,
                          style: AppText.listTitle.copyWith(fontSize: 14),
                        ),
                        Text(
                          expert.daId,
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (expert.specialisation.isNotEmpty)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        border: Border.all(color: _badgeBlue),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          expert.specialisation,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _badgeBlue,
                          ),
                        ),
                      ),
                    ),
                  Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.body,
                  ),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: pageBackground(context),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Column(
                    children: <Widget>[
                      if (expert.specialisation.isNotEmpty)
                        _Line(
                          label: l10n.teamExpertise,
                          value: expert.specialisation,
                        ),
                      if (expert.region.isNotEmpty)
                        _Line(label: l10n.teamRegion, value: expert.region),
                      if (expert.zone.isNotEmpty)
                        _Line(label: l10n.reportFieldZone, value: expert.zone),
                      if (expert.woreda.isNotEmpty)
                        _Line(label: l10n.teamWoreda, value: expert.woreda),
                      if (expert.kebele.isNotEmpty)
                        _Line(label: l10n.teamKebele, value: expert.kebele),
                      if (phone.isNotEmpty)
                        _Line(label: l10n.teamPhone, value: phone),
                      if (expert.email.isNotEmpty)
                        _Line(label: l10n.teamEmail, value: expert.email),
                      if (status.isNotEmpty)
                        _Line(label: l10n.teamStatus, value: status),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Advisor {
  const _Advisor({
    required this.name,
    required this.code,
    required this.specialty,
    this.unit = '',
    this.region = '',
    this.woreda = '',
    this.contact = '',
    this.email = '',
    this.status = '',
    this.availability = '',
    this.updated = '',
    this.placeholder = true,
  });

  final String name;
  final String code;
  final String specialty;
  final String unit;
  final String region;
  final String woreda;
  final String contact;
  final String email;
  final String status;
  final String availability;
  final String updated;
  final bool placeholder;
}

DaExpert _member(DaTeamAgent agent) {
  return DaExpert(
    daId: agent.daId,
    fullName: agent.fullName,
    email: '',
    phone: agent.phone,
    specialisation: _enumLabel(agent.specialisation),
    activeStatus: '',
    region: _placeName(agent.regionName, agent.region),
    zone: _placeName(agent.zoneName, agent.zone),
    woreda: _placeName(agent.woredaName, agent.woreda),
    kebele: _placeName(agent.kebeleName, agent.kebele),
    language: '',
  );
}

String _placeName(String name, String code) {
  if (name.isNotEmpty) {
    return name;
  }
  return code;
}

/// `CROP_PRODUCTION` and `LIVESTOCK` become "Crop production" and "Livestock".
String _enumLabel(String raw) {
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  if (!trimmed.contains('_') && trimmed != trimmed.toUpperCase()) {
    return trimmed;
  }
  final String lower = trimmed.replaceAll('_', ' ').toLowerCase();
  return lower[0].toUpperCase() + lower.substring(1);
}

_Advisor _advisorFrom(DaExpert expert) {
  final String phone = expert.phone.trim().isEmpty
      ? ''
      : expert.phone.contains(' ')
      ? expert.phone.trim()
      : displayFarmerPhone(expert.phone);
  return _Advisor(
    name: expert.fullName,
    code: expert.daId,
    specialty: expert.specialisation,
    unit: expert.unit,
    region: expert.region,
    woreda: expert.woreda,
    contact: phone,
    email: expert.email,
    status: expert.activeStatus,
    availability: expert.availability,
    updated: registryDateTime(expert.updatedAt),
    placeholder: false,
  );
}

/// Advisor directory. A signed-in session loads the registry list.
class AdvisorsPage extends ConsumerStatefulWidget {
  const AdvisorsPage({super.key, this.openExternal, this.shareExport});

  final Future<void> Function(Uri uri)? openExternal;
  final Future<void> Function(String filename, List<int> bytes)? shareExport;

  @override
  ConsumerState<AdvisorsPage> createState() => _AdvisorsPageState();
}

class _AdvisorsPageState extends ConsumerState<AdvisorsPage> {
  final TextEditingController _search = TextEditingController();
  List<DaExpert> _catalog = const <DaExpert>[];
  List<DaExpert> _experts = const <DaExpert>[];
  final Set<String> _specialisations = <String>{};
  final Set<String> _statuses = <String>{};
  final Set<String> _woredas = <String>{};
  bool _loading = true;
  int _ticket = 0;
  int? _open;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _exportAdvisors() {
    final List<DaExpert> people = _experts;
    return shareDirectory(
      context,
      people: people,
      baseName: 'advisors',
      shareExport: widget.shareExport,
    );
  }

  String _joined(Set<String> values) {
    if (values.isEmpty) {
      return '';
    }
    return values.join(',');
  }

  Future<void> _load() async {
    final int ticket = ++_ticket;
    final String query = _search.text.trim();
    final String status = _joined(_statuses);
    final String woreda = _joined(_woredas);
    final String specialisation = _joined(_specialisations);
    final bool fresh =
        query.isEmpty &&
        status.isEmpty &&
        woreda.isEmpty &&
        specialisation.isEmpty;
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || ticket != _ticket) {
      return;
    }
    if (account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!mounted || ticket != _ticket) {
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final ApiResult result = await api.advisorsAll(
        query: query,
        status: status,
        woreda: woreda,
        specialisation: specialisation,
      );
      if (!mounted || ticket != _ticket) {
        return;
      }
      if (!result.ok) {
        setState(() => _loading = false);
        return;
      }
      final List<DaExpert> advisors = advisorsFromResponse(result.json);
      setState(() {
        _experts = advisors;
        if (fresh) {
          _catalog = advisors;
        }
        _open = null;
        _loading = false;
      });
    } on Object {
      if (mounted && ticket == _ticket) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openFilters() async {
    final _AdvisorFilters? chosen = await showModalBottomSheet<_AdvisorFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return _AdvisorFilterSheet(
          catalog: _catalog,
          specialisations: _specialisations,
          statuses: _statuses,
          woredas: _woredas,
        );
      },
    );
    if (!mounted || chosen == null) {
      return;
    }
    setState(() {
      _specialisations
        ..clear()
        ..addAll(chosen.specialisations);
      _statuses
        ..clear()
        ..addAll(chosen.statuses);
      _woredas
        ..clear()
        ..addAll(chosen.woredas);
      _open = null;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.teamTitle, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('advisors-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                FarmerSearchBar(
                  controller: _search,
                  hint: l10n.farmersSearchHint,
                  onChanged: (_) {
                    setState(() => _open = null);
                    _load();
                  },
                  onFilter: _openFilters,
                  onDownload: () => _exportAdvisors(),
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const ListShimmer(key: Key('advisors-shimmer'), rows: 5)
                else if (_experts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: EmptyState(
                      icon: Icons.groups_outlined,
                      title: l10n.advisorsEmptyTitle,
                      message: l10n.advisorsEmptyMessage,
                    ),
                  )
                else
                  DecoratedBox(
                    decoration: visitCardDecoration(),
                    child: Column(
                      children: <Widget>[
                        for (int index = 0; index < _experts.length; index++)
                          _AdvisorRow(
                            advisor: _advisorFrom(_experts[index]),
                            open: _open == index,
                            divider: index > 0,
                            onToggle: () => setState(() {
                              _open = _open == index ? null : index;
                            }),
                            onView: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AdvisorDetailPage(
                                    advisor: _experts[index],
                                    openExternal: widget.openExternal,
                                  ),
                                ),
                              );
                            },
                          ),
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

class _EmptyTeam extends StatelessWidget {
  const _EmptyTeam({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 36, 20, 36),
        child: Column(
          children: <Widget>[
            const Icon(
              Icons.add_card_outlined,
              color: AppColors.body,
              size: 36,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.teamEmptyTitle,
              textAlign: TextAlign.center,
              style: AppText.listTitle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.teamEmptyBody,
              textAlign: TextAlign.center,
              style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdvisorFilters {
  const _AdvisorFilters({
    required this.specialisations,
    required this.statuses,
    required this.woredas,
  });

  final Set<String> specialisations;
  final Set<String> statuses;
  final Set<String> woredas;
}

class _AdvisorFilterSheet extends StatefulWidget {
  const _AdvisorFilterSheet({
    required this.catalog,
    required this.specialisations,
    required this.statuses,
    required this.woredas,
  });

  final List<DaExpert> catalog;
  final Set<String> specialisations;
  final Set<String> statuses;
  final Set<String> woredas;

  @override
  State<_AdvisorFilterSheet> createState() => _AdvisorFilterSheetState();
}

class _AdvisorFilterSheetState extends State<_AdvisorFilterSheet> {
  late final Set<String> _specialisations = Set<String>.of(
    widget.specialisations,
  );
  late final Set<String> _statuses = Set<String>.of(widget.statuses);
  late final Set<String> _woredas = Set<String>.of(widget.woredas);
  String? _open;

  List<String> _distinct(String Function(DaExpert expert) value) {
    final List<String> options = <String>[];
    for (final DaExpert expert in widget.catalog) {
      final String text = value(expert).trim();
      if (text.isNotEmpty && !options.contains(text)) {
        options.add(text);
      }
    }
    return options;
  }

  int _count(bool Function(DaExpert expert) match) {
    var count = 0;
    for (final DaExpert expert in widget.catalog) {
      if (match(expert)) {
        count++;
      }
    }
    return count;
  }

  void _toggle(Set<String> selected, String value) {
    setState(() {
      if (selected.contains(value)) {
        selected.remove(value);
      } else {
        selected.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> specialisations = _distinct(
      (DaExpert expert) => expert.specialisation,
    );
    final List<String> statuses = <String>[
      'Active',
      'On leave',
      for (final String status in _distinct(
        (DaExpert expert) => expert.activeStatus,
      ))
        if (status.toLowerCase() != 'active' &&
            status.toLowerCase() != 'on leave')
          status,
    ];
    final List<String> woredas = _distinct((DaExpert expert) => expert.woreda);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.92,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
              child: Row(
                children: <Widget>[
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.greenBackground,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: const SizedBox.square(
                      dimension: 36,
                      child: Icon(
                        Icons.tune,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.farmersAdvancedFilters,
                      style: AppText.listTitle.copyWith(fontSize: 18),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.buttonBorder),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                children: <Widget>[
                  _FilterMenu(
                    label: l10n.profileSpecialisation,
                    allLabel: l10n.advisorAllSpecialisations,
                    allMenu: l10n.advisorAllSpecialisationsMenu,
                    searchHint: l10n.advisorSearchSpecialisation,
                    options: specialisations,
                    selected: _specialisations,
                    open: _open == 'specialisation',
                    total: widget.catalog.length,
                    countOf: (String value) => _count(
                      (DaExpert expert) => expert.specialisation == value,
                    ),
                    onOpen: () => setState(() {
                      _open = _open == 'specialisation'
                          ? null
                          : 'specialisation';
                    }),
                    onToggle: (String value) =>
                        _toggle(_specialisations, value),
                    onAll: () => setState(_specialisations.clear),
                  ),
                  const SizedBox(height: 16),
                  _FilterMenu(
                    label: l10n.teamStatus,
                    allLabel: l10n.advisorAllStatus,
                    allMenu: l10n.advisorAllStatus,
                    searchHint: l10n.advisorSearchStatus,
                    options: statuses,
                    selected: _statuses,
                    open: _open == 'status',
                    total: widget.catalog.length,
                    labelOf: (String value) => _statusLabel(l10n, value),
                    countOf: (String value) => _count(
                      (DaExpert expert) =>
                          expert.activeStatus.toLowerCase() ==
                          value.toLowerCase(),
                    ),
                    onOpen: () => setState(() {
                      _open = _open == 'status' ? null : 'status';
                    }),
                    onToggle: (String value) => _toggle(_statuses, value),
                    onAll: () => setState(_statuses.clear),
                  ),
                  const SizedBox(height: 16),
                  _FilterMenu(
                    label: l10n.teamWoreda,
                    allLabel: l10n.advisorAllWoredas,
                    allMenu: l10n.advisorAllWoredas,
                    searchHint: l10n.advisorSearchWoreda,
                    options: woredas,
                    selected: _woredas,
                    open: _open == 'woreda',
                    total: widget.catalog.length,
                    countOf: (String value) =>
                        _count((DaExpert expert) => expert.woreda == value),
                    onOpen: () => setState(() {
                      _open = _open == 'woreda' ? null : 'woreda';
                    }),
                    onToggle: (String value) => _toggle(_woredas, value),
                    onAll: () => setState(_woredas.clear),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.buttonBorder),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _SheetButton(
                      label: l10n.advisorResetFilters,
                      filled: false,
                      onTap: () => Navigator.of(context).pop(
                        const _AdvisorFilters(
                          specialisations: <String>{},
                          statuses: <String>{},
                          woredas: <String>{},
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SheetButton(
                      label: l10n.advisorApplyFilters,
                      filled: true,
                      onTap: () => Navigator.of(context).pop(
                        _AdvisorFilters(
                          specialisations: Set<String>.of(_specialisations),
                          statuses: Set<String>.of(_statuses),
                          woredas: Set<String>.of(_woredas),
                        ),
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
}

String _statusLabel(AppLocalizations l10n, String value) {
  if (value.toLowerCase() == 'active') {
    return l10n.teamActive;
  }
  if (value.toLowerCase() == 'on leave') {
    return l10n.advisorOnLeave;
  }
  return value;
}

class _FilterMenu extends StatefulWidget {
  const _FilterMenu({
    required this.label,
    required this.allLabel,
    required this.allMenu,
    required this.searchHint,
    required this.options,
    required this.selected,
    required this.open,
    required this.total,
    required this.countOf,
    required this.onOpen,
    required this.onToggle,
    required this.onAll,
    this.labelOf,
  });

  final String label;
  final String allLabel;
  final String allMenu;
  final String searchHint;
  final List<String> options;
  final Set<String> selected;
  final bool open;
  final int total;
  final int Function(String value) countOf;
  final VoidCallback onOpen;
  final ValueChanged<String> onToggle;
  final VoidCallback onAll;
  final String Function(String value)? labelOf;

  @override
  State<_FilterMenu> createState() => _FilterMenuState();
}

class _FilterMenuState extends State<_FilterMenu> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String shown = widget.selected.isEmpty
        ? widget.allLabel
        : widget.selected
              .map((String value) => widget.labelOf?.call(value) ?? value)
              .join(', ');
    final String needle = _query.text.trim().toLowerCase();
    final List<String> options = <String>[
      for (final String option in widget.options)
        if (needle.isEmpty ||
            (widget.labelOf?.call(option) ?? option).toLowerCase().contains(
              needle,
            ))
          option,
    ];
    final bool all = widget.selected.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.label,
          style: AppText.listTitle.copyWith(
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: AppFieldStyle.box(AppFieldStyle.hasText(shown)).copyWith(
            border: Border.all(
              color: widget.open ? AppColors.visitGreen : AppFieldStyle.edge,
              width: widget.open ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: <Widget>[
              GestureDetector(
                onTap: widget.onOpen,
                behavior: HitTestBehavior.opaque,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            shown,
                            style: AppFieldStyle.textStyle(
                              AppFieldStyle.hasText(shown),
                            ),
                          ),
                        ),
                        Icon(
                          widget.open
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppFieldStyle.caret,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.open) ...<Widget>[
                _FilterChoice(
                  label: widget.allMenu,
                  count: widget.total,
                  checked: all,
                  showMark: all,
                  onTap: widget.onAll,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: ListenableBuilder(
                    listenable: _query,
                    builder: (BuildContext context, Widget? _) {
                      final bool filled = AppFieldStyle.hasText(_query.text);
                      return TextField(
                        controller: _query,
                        onChanged: (_) => setState(() {}),
                        style: AppFieldStyle.textStyle(filled, fontSize: 14),
                        decoration: AppFieldStyle.decoration(
                          filled: filled,
                          hintText: widget.searchHint,
                          prefixIcon: Icon(
                            Icons.search,
                            size: 18,
                            color: AppFieldStyle.ink(filled),
                          ),
                          suffixIcon: SearchClearButton(
                            controller: _query,
                            onCleared: () => setState(() {}),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                for (final String option in options)
                  _FilterChoice(
                    label: widget.labelOf?.call(option) ?? option,
                    count: widget.countOf(option),
                    checked: widget.selected.contains(option),
                    onTap: () => widget.onToggle(option),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChoice extends StatelessWidget {
  const _FilterChoice({
    required this.label,
    required this.count,
    required this.checked,
    required this.onTap,
    this.showMark = false,
  });

  final String label;
  final int count;
  final bool checked;
  final bool showMark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color tone = checked ? AppColors.primary : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ColoredBox(
        color: checked ? AppColors.greenBackground : AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(
                checked ? Icons.check_box : Icons.check_box_outline_blank,
                color: checked ? AppColors.primary : AppColors.body,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    fontSize: 15,
                    fontWeight: checked ? FontWeight.w600 : FontWeight.w500,
                    color: tone,
                  ),
                ),
              ),
              if (showMark)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(Icons.check, color: AppColors.primary, size: 18),
                ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: Text(
                    '$count',
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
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

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(
            color: filled ? AppColors.primary : AppColors.buttonBorder,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Text(
              label,
              style: AppText.listTitle.copyWith(
                fontSize: 15,
                color: filled ? AppColors.onFilled : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdvisorRow extends StatelessWidget {
  const _AdvisorRow({
    required this.advisor,
    required this.open,
    required this.divider,
    required this.onToggle,
    required this.onView,
  });

  final _Advisor advisor;
  final bool open;
  final bool divider;
  final VoidCallback onToggle;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String status = advisor.status.toLowerCase() == 'active'
        ? l10n.teamActive
        : advisor.status;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? const Border(top: BorderSide(color: AppColors.buttonBorder))
            : null,
      ),
      child: Column(
        children: <Widget>[
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          advisor.name,
                          style: AppText.listTitle.copyWith(fontSize: 14),
                        ),
                        Text(
                          advisor.code,
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (advisor.specialty.isNotEmpty)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        border: Border.all(color: _badgeBlue),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          advisor.specialty,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _badgeBlue,
                          ),
                        ),
                      ),
                    ),
                  Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.body,
                  ),
                ],
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: pageBackground(context),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Column(
                    children: <Widget>[
                      _Line(
                        label: l10n.teamMoaUnit,
                        value: _advisorValue(
                          advisor.unit,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                      ),
                      _Line(
                        label: l10n.teamRegion,
                        value: _advisorValue(
                          advisor.region,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                      ),
                      _Line(
                        label: l10n.teamContact,
                        value: _advisorValue(
                          advisor.contact,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                      ),
                      _Line(
                        label: l10n.teamLastUpdated,
                        value: _advisorValue(
                          advisor.updated,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                      ),
                      _Line(
                        label: l10n.teamWoreda,
                        value: _advisorValue(
                          advisor.woreda,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                      ),
                      _Line(
                        label: l10n.teamEmail,
                        value: _advisorValue(
                          advisor.email,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                        fillRemaining: true,
                      ),
                      _Line(
                        label: l10n.teamStatus,
                        value: _advisorValue(
                          status,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                      ),
                      _Line(
                        label: l10n.teamAvailability,
                        value: _advisorValue(
                          advisor.availability,
                          l10n.teamMark,
                          advisor.placeholder,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                l10n.teamAction.toUpperCase(),
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: onView,
                              behavior: HitTestBehavior.opaque,
                              child: Text(
                                l10n.visitView,
                                style: AppText.listTitle.copyWith(
                                  fontSize: 14,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String _advisorValue(String value, String mark, bool placeholder) {
  if (value.isNotEmpty) {
    return value;
  }
  return placeholder ? mark : 'NA';
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.fillRemaining = false,
  });

  final String label;
  final String value;
  final bool fillRemaining;

  @override
  Widget build(BuildContext context) {
    final Text labelText = Text(
      label.toUpperCase(),
      style: AppText.listSubtitle.copyWith(fontSize: 12),
    );
    final Text valueText = Text(
      value,
      textAlign: TextAlign.right,
      style: AppText.listTitle.copyWith(fontSize: 13),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (fillRemaining) labelText else Expanded(child: labelText),
          const SizedBox(width: 12),
          if (fillRemaining)
            Expanded(child: valueText)
          else
            Flexible(child: valueText),
        ],
      ),
    );
  }
}

Future<void> shareDirectory(
  BuildContext context, {
  required List<DaExpert> people,
  required String baseName,
  Future<void> Function(String filename, List<int> bytes)? shareExport,
}) async {
  final String? format = await showVisitExportSheet(context);
  if (format == null || !context.mounted) {
    return;
  }
  final AppLocalizations l10n = AppLocalizations.of(context);
  final TeamExportKind kind = format == l10n.exportPdf
      ? TeamExportKind.pdf
      : format == l10n.exportExcel
      ? TeamExportKind.excel
      : TeamExportKind.csv;
  final String filename = teamExportFilename(baseName, kind);
  final List<int> bytes = await teamExportBytes(people, kind);
  if (shareExport != null) {
    await shareExport(filename, bytes);
    return;
  }
  try {
    final String saved = await saveTeamDownload(
      filename: filename,
      bytes: bytes,
    );
    if (!context.mounted) {
      return;
    }
    final bool amharic = Localizations.localeOf(context).languageCode == 'am';
    final String message = amharic
        ? 'ወደ ማውረጃዎች ተቀምጧል: $saved'
        : 'Saved to Downloads: $saved';
    await openAppSuccessPage(context, title: message);
  } on Object {
    if (!context.mounted) {
      return;
    }
    final bool amharic = Localizations.localeOf(context).languageCode == 'am';
    await showAppErrorAlert(
      context,
      amharic ? 'ፋይሉን ማስቀመጥ አልተቻለም።' : 'Could not save the file.',
    );
  }
}
