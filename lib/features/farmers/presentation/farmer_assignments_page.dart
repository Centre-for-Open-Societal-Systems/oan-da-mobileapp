import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';
import 'farmer_profile_avatar.dart';
import 'farmer_profile_page.dart';
import 'farmers_widgets.dart';

/// Farmers currently assigned to the signed-in agent.
class FarmerAssignmentsPage extends ConsumerStatefulWidget {
  const FarmerAssignmentsPage({super.key});

  @override
  ConsumerState<FarmerAssignmentsPage> createState() =>
      _FarmerAssignmentsPageState();
}

class _FarmerAssignmentsPageState extends ConsumerState<FarmerAssignmentsPage> {
  final TextEditingController _search = TextEditingController();
  List<DaFarmerAssignment> _rows = const <DaFarmerAssignment>[];
  List<DaKebeleAssignment> _kebeleRows = const <DaKebeleAssignment>[];
  DaDirectoryAgent? _currentAgent;
  Map<String, String> _people = const <String, String>{};
  Map<String, String> _registrationIds = const <String, String>{};
  Map<String, RegistryFarmer> _directory = const <String, RegistryFarmer>{};
  Set<String> _open = <String>{};
  String _signedInName = '';
  String _signedInDaId = '';
  bool _failed = false;
  bool _farmersFailed = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    _signedInName = account.fullName.trim();
    _signedInDaId = account.daId.trim();
    if (account.token.isEmpty) {
      setState(() {
        _rows = const <DaFarmerAssignment>[];
        _kebeleRows = const <DaKebeleAssignment>[];
        _currentAgent = null;
        _failed = false;
        _loading = false;
      });
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() {
          _rows = const <DaFarmerAssignment>[];
          _kebeleRows = const <DaKebeleAssignment>[];
          _currentAgent = null;
          _failed = false;
          _loading = false;
        });
      }
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final String signedInUser = registryUserId(account.serverBody);
    final List<ApiResult?> directoryCalls = await Future.wait<ApiResult?>(
      <Future<ApiResult?>>[
        _call(api.daAgents()),
        _call(api.assignments(limit: 500)),
      ],
    );
    final ApiResult? agentsResult = directoryCalls[0];
    final ApiResult? assignmentsResult = directoryCalls[1];
    final List<DaDirectoryAgent> agents =
        agentsResult != null && agentsResult.ok
        ? daAgentsFromResponse(agentsResult.json)
        : const <DaDirectoryAgent>[];
    final DaDirectoryAgent? current = currentDaAgent(
      agents: agents,
      userId: signedInUser,
      daId: account.daId,
      fullName: account.fullName,
    );
    final String agentUser = (current?.agentUser.isNotEmpty ?? false)
        ? current!.agentUser
        : signedInUser;
    final ApiResult? assigned = agentUser.isEmpty
        ? null
        : await _call(
            api.farmerAssignments(agent: agentUser, limit: 500, start: 0),
          );
    final ApiResult? team = await _call(api.myTeamAll());
    final ApiResult? directory = await _call(api.farmersAll(pageSize: 500));
    if (!mounted) {
      return;
    }
    final DaTeamDirectory people = team != null && team.ok
        ? teamDirectoryFromResponse(team.json)
        : const DaTeamDirectory(
            agents: <DaTeamAgent>[],
            supervisorName: '',
            supervisorUser: '',
          );
    final Map<String, String> names = <String, String>{};
    void person(String id, String name) {
      if (id.isNotEmpty && name.isNotEmpty) {
        names[id] = name;
      }
    }

    person(people.supervisorUser, people.supervisorName);
    for (final DaTeamAgent member in people.agents) {
      person(member.user, member.fullName);
    }
    for (final DaDirectoryAgent member in agents) {
      person(member.user, member.fullName);
      person(member.name, member.fullName);
      person(member.daId, member.fullName);
    }
    final List<DaKebeleAssignment> kebeleRows =
        assignmentsResult != null && assignmentsResult.ok
        ? kebeleAssignmentsFromResponse(assignmentsResult.json)
        : const <DaKebeleAssignment>[];
    final DaFarmerAssignmentPage page = assigned != null && assigned.ok
        ? farmerAssignmentsFromResponse(assigned.json)
        : const DaFarmerAssignmentPage(items: <DaFarmerAssignment>[], total: 0);
    final Map<String, String> registrationIds = <String, String>{};
    final Map<String, RegistryFarmer> farmers = <String, RegistryFarmer>{};
    if (directory != null && directory.ok) {
      for (final RegistryFarmer farmer in farmersFromResponse(directory.json)) {
        if (farmer.farmerId.isEmpty) {
          continue;
        }
        farmers[farmer.farmerId] = farmer;
        if (farmer.regId.isNotEmpty) {
          registrationIds[farmer.farmerId] = farmer.regId;
        }
      }
    }
    final List<DaKebeleAssignment> mine = <DaKebeleAssignment>[
      for (final DaKebeleAssignment row in kebeleRows)
        if (assignmentBelongsToAgent(
          row,
          userId: agentUser,
          daId: current?.daId ?? account.daId,
          fullName: current?.fullName ?? account.fullName,
          agentName: current?.name ?? '',
        ))
          row,
    ];
    final bool agentsFailed = agentsResult == null || !agentsResult.ok;
    final bool assignmentsFailed =
        assignmentsResult == null || !assignmentsResult.ok;
    final bool farmersFailed = assigned == null || !assigned.ok;
    setState(() {
      _people = names;
      _registrationIds = registrationIds;
      _directory = farmers;
      _currentAgent = current;
      _rows = page.items;
      _kebeleRows = mine.isEmpty && (agentUser.isEmpty && account.daId.isEmpty)
          ? kebeleRows
          : mine;
      _open = <String>{};
      _farmersFailed = agentUser.isNotEmpty && farmersFailed;
      _failed =
          agents.isEmpty &&
          mine.isEmpty &&
          page.items.isEmpty &&
          agentsFailed &&
          assignmentsFailed &&
          farmersFailed;
      _loading = false;
    });
  }

  Future<ApiResult?> _call(Future<ApiResult> request) async {
    try {
      return await request;
    } on Object {
      return null;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _person(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return _people[trimmed] ?? trimmed;
  }

  String _farmerId(DaFarmerAssignment row) {
    final String registration = _registrationIds[row.farmerId] ?? '';
    if (registration.isNotEmpty) {
      return registration;
    }
    return row.farmerId;
  }

  void _toggle(DaFarmerAssignment row) {
    setState(() {
      if (!_open.add(row.id)) {
        _open.remove(row.id);
      }
    });
  }

  void _view(DaFarmerAssignment row) {
    final RegistryFarmer? known = _directory[row.farmerId];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FarmerProfilePage(
          farmer: RegistryFarmer(
            farmerId: row.farmerId,
            name: row.farmerName,
            regId: _registrationIds[row.farmerId] ?? known?.regId ?? '',
            kebele: _place(row, kebele: true),
            woreda: _place(row, kebele: false),
            region: known?.region ?? '',
            phone: known?.phone ?? '',
            photoUrl: known?.photoUrl ?? '',
          ),
        ),
      ),
    );
  }

  String _agentName(DaFarmerAssignment row) {
    final String name = row.agentName.trim();
    if (name.isNotEmpty) {
      return name;
    }
    final String directory = _currentAgent?.fullName.trim() ?? '';
    if (directory.isNotEmpty) {
      return directory;
    }
    return _signedInName;
  }

  String _daId(DaFarmerAssignment row) {
    final String id = row.daId.trim();
    if (id.isNotEmpty) {
      return id;
    }
    final String directory = _currentAgent?.daId.trim() ?? '';
    if (directory.isNotEmpty) {
      return directory;
    }
    return _signedInDaId;
  }

  String _place(DaFarmerAssignment row, {required bool kebele}) {
    final RegistryFarmer? known = _directory[row.farmerId];
    final String named = (kebele ? known?.kebele : known?.woreda)?.trim() ?? '';
    if (named.isNotEmpty && !_areaCode(named)) {
      return named;
    }
    if (kebele && row.kebele.trim().isNotEmpty && !_areaCode(row.kebele)) {
      return row.kebele.trim();
    }
    return '';
  }

  String _activityKebele(DaKebeleAssignment row) {
    if (row.kebeleName.trim().isNotEmpty && !_areaCode(row.kebeleName)) {
      return row.kebeleName.trim();
    }
    if (row.kebele.trim().isNotEmpty && !_areaCode(row.kebele)) {
      return row.kebele.trim();
    }
    final String directory = _currentAgent?.kebele.trim() ?? '';
    if (directory.isNotEmpty && !_areaCode(directory)) {
      return directory;
    }
    if (row.kebele.trim().isNotEmpty) {
      return row.kebele.trim();
    }
    return directory;
  }

  List<_ActivityEvent> _activity(AppLocalizations l10n) {
    final List<_ActivityEvent> events = <_ActivityEvent>[
      for (final DaFarmerAssignment row in _rows)
        if (row.farmerName.trim().isNotEmpty)
          _ActivityEvent(
            title: l10n.farmersAssignedToYou(row.farmerName.trim()),
            when: assignmentActivityWhen(row.assignedAt),
            at: assignmentActivityAt(row.assignedAt),
          ),
      for (final DaKebeleAssignment row in _kebeleRows)
        if (_activityKebele(row).isNotEmpty)
          _ActivityEvent(
            title: l10n.farmersKebeleAssignedToYou(_activityKebele(row)),
            when: assignmentActivityWhen(row.effectiveDate),
            at: assignmentActivityAt(row.effectiveDate),
          ),
    ];
    events.sort((_ActivityEvent a, _ActivityEvent b) {
      final DateTime? left = a.at;
      final DateTime? right = b.at;
      if (left == null && right == null) {
        return 0;
      }
      if (left == null) {
        return 1;
      }
      if (right == null) {
        return -1;
      }
      return right.compareTo(left);
    });
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<DaFarmerAssignment> shown = <DaFarmerAssignment>[
      for (final DaFarmerAssignment row in _rows)
        if (query.isEmpty ||
            row.farmerName.toLowerCase().contains(query) ||
            row.farmerId.toLowerCase().contains(query) ||
            _farmerId(row).toLowerCase().contains(query) ||
            _agentName(row).toLowerCase().contains(query) ||
            _daId(row).toLowerCase().contains(query) ||
            (_directory[row.farmerId]?.phone.toLowerCase().contains(query) ??
                false) ||
            _person(row.assignedBy).toLowerCase().contains(query))
          row,
    ];
    final List<_ActivityEvent> activity = <_ActivityEvent>[
      for (final _ActivityEvent event in _activity(l10n))
        if (query.isEmpty || event.title.toLowerCase().contains(query)) event,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.farmersAgentAssignment,
            showReadScreen: false,
          ),
          Expanded(
            child: ListView(
              key: const Key('farmer-assignments-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                const SizedBox(height: 8),
                _SectionTitle(
                  l10n.farmersAssignedToMe.toUpperCase(),
                  key: const Key('farmers-assigned-to-me'),
                ),
                const SizedBox(height: 10),
                if (_rows.isNotEmpty) ...<Widget>[
                  FarmerSearchBar(
                    controller: _search,
                    hint: l10n.farmersSearchHint,
                    onChanged: (_) => setState(() {}),
                    showFilter: false,
                  ),
                  const SizedBox(height: 12),
                ],
                if (_loading)
                  const ListShimmer(key: Key('assignments-shimmer'), rows: 4)
                else if (_failed)
                  _Retry(label: l10n.farmersCouldNotLoad, onTap: _load)
                else ...<Widget>[
                  if (_farmersFailed)
                    _Retry(label: l10n.farmersCouldNotLoad, onTap: _load)
                  else if (_rows.isEmpty) ...<Widget>[
                    _EmptyCard(l10n.farmersNoneAssignedYet),
                    const SizedBox(height: 20),
                  ],
                  for (final DaFarmerAssignment row in shown) ...<Widget>[
                    _FarmerAssignmentCard(
                      agentName: _agentName(row).trim().isEmpty
                          ? l10n.farmersAssignedEmpty
                          : _agentName(row),
                      daId: _daId(row),
                      row: row,
                      farmerId: _farmerId(row),
                      kebele: _shown(l10n, _place(row, kebele: true)),
                      woreda: _shown(l10n, _place(row, kebele: false)),
                      assignedOn: row.assignedAt.isEmpty
                          ? l10n.farmersAssignedEmpty
                          : assignmentDateLabel(row.assignedAt),
                      assignedBy: _shown(l10n, _person(row.assignedBy)),
                      expanded: _open.contains(row.id),
                      onToggle: () => _toggle(row),
                      onView: () => _view(row),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (shown.isNotEmpty) const SizedBox(height: 8),
                  _SectionTitle(
                    l10n.farmersRecentAssignmentActivity,
                    key: const Key('recent-assignment-activity'),
                  ),
                  const SizedBox(height: 10),
                  if (activity.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
                      child: Text(
                        l10n.farmersNoFarmers,
                        textAlign: TextAlign.center,
                        style: AppText.listSubtitle,
                      ),
                    )
                  else
                    for (final _ActivityEvent event in activity) ...<Widget>[
                      _ActivityCard(title: event.title, when: event.when),
                      const SizedBox(height: 10),
                    ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _shown(AppLocalizations l10n, String value) {
  final String text = value.trim();
  if (text.isEmpty) {
    return l10n.farmersAssignedEmpty;
  }
  return text;
}

bool _areaCode(String value) {
  return RegExp(r'^ET\d+$').hasMatch(value.trim());
}

class _ActivityEvent {
  const _ActivityEvent({
    required this.title,
    required this.when,
    required this.at,
  });

  final String title;
  final String when;
  final DateTime? at;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppText.listSubtitle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('farmer-assignments-empty'),
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppText.listSubtitle.copyWith(fontSize: 14),
        ),
      ),
    );
  }
}

class _FarmerAssignmentCard extends StatelessWidget {
  const _FarmerAssignmentCard({
    required this.agentName,
    required this.daId,
    required this.row,
    required this.farmerId,
    required this.kebele,
    required this.woreda,
    required this.assignedOn,
    required this.assignedBy,
    required this.expanded,
    required this.onToggle,
    required this.onView,
  });

  final String agentName;
  final String daId;
  final DaFarmerAssignment row;
  final String farmerId;
  final String kebele;
  final String woreda;
  final String assignedOn;
  final String assignedBy;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          children: <Widget>[
            InkWell(
              onTap: onToggle,
              child: Row(
                children: <Widget>[
                  _Initials(_initials(agentName)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          agentName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listTitle.copyWith(fontSize: 16),
                        ),
                        if (daId.isNotEmpty)
                          Text(
                            daId,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.body,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                border: Border.all(color: AppColors.homeCardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: Row(
                  children: <Widget>[
                    Text(
                      '${l10n.farmersFarmerAssigned}:',
                      style: AppText.listTitle.copyWith(fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    FarmerProfileAvatar(
                      initials: _initials(row.farmerName),
                      farmerIds: <String>[farmerId, row.farmerId],
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            row.farmerName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listTitle.copyWith(fontSize: 14),
                          ),
                          if (farmerId.isNotEmpty)
                            Text(
                              farmerId,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (expanded) ...<Widget>[
              const SizedBox(height: 12),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.statusFill,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    children: <Widget>[
                      _Detail(l10n.farmersAssignedOn, assignedOn),
                      _Detail(l10n.farmersKebele, kebele),
                      _Detail(l10n.farmersWoreda, woreda),
                      _Detail(l10n.farmersAssignedBy, assignedBy),
                      _Detail(
                        l10n.farmersAction,
                        l10n.farmersView,
                        onTap: onView,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.title, required this.when});

  final String title;
  final String when;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '•',
                  style: AppText.listTitle.copyWith(fontSize: 16, height: 1.3),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                ),
              ],
            ),
            if (when.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 18),
                child: Text(
                  when,
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value, {this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Text valueText = Text(
      value,
      textAlign: TextAlign.right,
      style: AppText.listTitle.copyWith(
        color: onTap == null ? AppColors.textPrimary : AppColors.primary,
        fontSize: 13,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: AppText.listSubtitle.copyWith(
                fontSize: 11,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: onTap == null
                ? valueText
                : GestureDetector(
                    onTap: onTap,
                    behavior: HitTestBehavior.opaque,
                    child: valueText,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Center(
          child: Text(
            text,
            style: AppText.listTitle.copyWith(
              color: AppColors.visitGreen,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 16),
      child: Column(
        children: <Widget>[
          Text(label, style: AppText.listSubtitle),
          TextButton(onPressed: onTap, child: Text(label)),
        ],
      ),
    );
  }
}

String _initials(String name) {
  final List<String> parts = name
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .take(2)
      .toList();
  if (parts.isEmpty) {
    return '';
  }
  return parts.map((String part) => part[0].toUpperCase()).join();
}
