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
import 'farmer_profile_page.dart';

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
  Map<String, String> _people = const <String, String>{};
  Map<String, String> _registrationIds = const <String, String>{};
  int _total = 0;
  bool _failed = false;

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
    if (account == null || account.token.isEmpty) {
      setState(() {
        _rows = const <DaFarmerAssignment>[];
        _failed = false;
      });
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() {
          _rows = const <DaFarmerAssignment>[];
          _failed = false;
        });
      }
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final String agent = registryUserId(account.serverBody);
    final ApiResult? team = await _call(api.myTeam());
    final ApiResult? assigned = agent.isEmpty
        ? null
        : await _call(api.farmerAssignments(agent: agent));
    final ApiResult? directory = await _call(api.farmers(pageSize: 500));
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
    final DaFarmerAssignmentPage page = assigned != null && assigned.ok
        ? farmerAssignmentsFromResponse(assigned.json)
        : const DaFarmerAssignmentPage(items: <DaFarmerAssignment>[], total: 0);
    final Map<String, String> registrationIds = <String, String>{};
    if (directory != null && directory.ok) {
      for (final RegistryFarmer farmer in farmersFromResponse(directory.json)) {
        if (farmer.farmerId.isNotEmpty && farmer.regId.isNotEmpty) {
          registrationIds[farmer.farmerId] = farmer.regId;
        }
      }
    }
    setState(() {
      _people = names;
      _registrationIds = registrationIds;
      _rows = page.items;
      _total = page.total;
      _failed = page.items.isEmpty && (assigned == null || !assigned.ok);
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

  void _open(DaFarmerAssignment row) {
    final String registration = _registrationIds[row.farmerId] ?? '';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FarmerProfilePage(
          farmer: RegistryFarmer(
            farmerId: row.farmerId,
            name: row.farmerName,
            regId: registration,
            kebele: row.kebele,
            woreda: '',
            region: '',
            phone: '',
          ),
        ),
      ),
    );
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
            _person(row.assignedBy).toLowerCase().contains(query))
          row,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.farmersAssignments, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('farmer-assignments-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                l10n.farmersAssignedToMe,
                                style: AppText.listTitle.copyWith(fontSize: 18),
                              ),
                            ),
                            Text(
                              l10n.farmersAssignedCount(
                                _total == 0 ? shown.length : _total,
                              ),
                              style: AppText.listSubtitle,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          style: AppFieldStyle.textStyle(
                            AppFieldStyle.hasText(_search.text),
                            fontSize: 14,
                          ),
                          decoration: AppFieldStyle.decoration(
                            filled: AppFieldStyle.hasText(_search.text),
                            hintText: l10n.farmersAssignedSearch,
                            prefixIcon: Icon(
                              Icons.search,
                              color: AppFieldStyle.ink(
                                AppFieldStyle.hasText(_search.text),
                              ),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _FarmerTable(
                          rows: shown,
                          farmer: l10n.farmersFarmer,
                          date: l10n.farmersEffectiveDate,
                          assignedBy: l10n.farmersAssignedBy,
                          idFor: _farmerId,
                          person: _person,
                          onOpen: _open,
                        ),
                        if (_failed)
                          _Retry(label: l10n.farmersCouldNotLoad, onTap: _load)
                        else if (shown.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
                            child: Text(
                              l10n.farmersNoFarmers,
                              style: AppText.listSubtitle,
                            ),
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

class _FarmerTable extends StatelessWidget {
  const _FarmerTable({
    required this.rows,
    required this.farmer,
    required this.date,
    required this.assignedBy,
    required this.idFor,
    required this.person,
    required this.onOpen,
  });

  final List<DaFarmerAssignment> rows;
  final String farmer;
  final String date;
  final String assignedBy;
  final String Function(DaFarmerAssignment row) idFor;
  final String Function(String raw) person;
  final ValueChanged<DaFarmerAssignment> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _Header(farmer: farmer, date: date, by: assignedBy),
        for (final DaFarmerAssignment row in rows)
          _FarmerLine(
            row: row,
            farmerId: idFor(row),
            assignedBy: person(row.assignedBy),
            onTap: () => onOpen(row),
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.farmer,
    required this.date,
    required this.by,
  });

  final String farmer;
  final String date;
  final String by;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppText.listSubtitle.copyWith(fontSize: 12);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(flex: 5, child: Text(farmer, style: style)),
          Expanded(flex: 4, child: Text(date, style: style)),
          Expanded(flex: 3, child: Text(by, style: style)),
        ],
      ),
    );
  }
}

class _FarmerLine extends StatelessWidget {
  const _FarmerLine({
    required this.row,
    required this.farmerId,
    required this.assignedBy,
    required this.onTap,
  });

  final DaFarmerAssignment row;
  final String farmerId;
  final String assignedBy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String when = row.assignedAt.isEmpty
        ? ''
        : assignmentDateLabel(row.assignedAt);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.homeCardBorder)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              flex: 5,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Initials(_initials(row.farmerName)),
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
                            style: AppText.listSubtitle.copyWith(fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  when,
                  style: AppText.listTitle.copyWith(fontSize: 13),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  assignedBy,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listTitle.copyWith(fontSize: 13),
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
        dimension: 36,
        child: Center(
          child: Text(
            text,
            style: AppText.listTitle.copyWith(
              color: AppColors.visitGreen,
              fontSize: 12,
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
