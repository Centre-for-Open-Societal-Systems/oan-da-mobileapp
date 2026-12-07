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

/// Assignment summary. Woreda names come from the master areas registry.
class FarmerAssignmentsPage extends ConsumerStatefulWidget {
  const FarmerAssignmentsPage({super.key});

  @override
  ConsumerState<FarmerAssignmentsPage> createState() =>
      _FarmerAssignmentsPageState();
}

class _FarmerAssignmentsPageState extends ConsumerState<FarmerAssignmentsPage> {
  final TextEditingController _search = TextEditingController();
  List<MasterArea> _areas = const <MasterArea>[];
  DaAssignment? _assignment;
  bool _failed = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    ApiResult? areasResult;
    ApiResult? assignmentResult;
    try {
      areasResult = await api.masterAreas(level: 'Woreda');
    } on Object {
      areasResult = null;
    }
    try {
      assignmentResult = await api.assignmentMe();
    } on Object {
      assignmentResult = null;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      if (areasResult != null && areasResult.ok) {
        _areas = masterAreasFromResponse(areasResult.json);
        _failed = false;
      } else {
        _areas = const <MasterArea>[];
        _failed = true;
      }
      if (assignmentResult != null && assignmentResult.ok) {
        _assignment = assignmentFromResponse(assignmentResult.json);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Name for the assignment woreda. A catalog code wins, then the text
  /// itself, then the longest woreda code that prefixes the kebele code.
  String _woredaName(DaAssignment assignment) {
    final String raw = assignment.woreda.trim();
    for (final MasterArea area in _areas) {
      if (area.code.isNotEmpty && area.code == raw) {
        return _label(area);
      }
    }
    for (final MasterArea area in _areas) {
      final String name = _label(area);
      if (name.isNotEmpty && name.toLowerCase() == raw.toLowerCase()) {
        return name;
      }
    }
    MasterArea? prefix;
    for (final MasterArea area in _areas) {
      if (area.code.isEmpty || !assignment.kebele.startsWith(area.code)) {
        continue;
      }
      if (prefix == null || area.code.length > prefix.code.length) {
        prefix = area;
      }
    }
    if (prefix != null) {
      return _label(prefix);
    }
    return raw;
  }

  String _label(MasterArea area) {
    final Locale locale = Localizations.localeOf(context);
    if (locale.languageCode == 'am' && area.nameAm.isNotEmpty) {
      return area.nameAm;
    }
    if (area.nameEn.isNotEmpty) {
      return area.nameEn;
    }
    return area.code;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DaAssignment? assignment = _assignment;
    final String kebeleValue = assignment == null
        ? l10n.farmersDash
        : (assignment.kebeleName.isNotEmpty
              ? assignment.kebeleName
              : (assignment.kebele.isNotEmpty
                    ? assignment.kebele
                    : l10n.farmersDash));
    final String woredaName = assignment == null
        ? ''
        : _woredaName(assignment);
    final String? kebeleDetail = woredaName.isEmpty
        ? null
        : l10n.farmersWoredaLine(woredaName);
    final String linkedValue = assignment == null
        ? '1'
        : '${assignment.farmerCount}';
    final String? linkedDetail = assignment != null &&
            assignment.farmerCount == 0
        ? l10n.farmersNoFarmers
        : null;
    final String effectiveValue =
        assignment == null || assignment.effectiveDate.isEmpty
        ? l10n.farmersDash
        : assignmentDateLabel(assignment.effectiveDate);
    final String assignedValue = assignment == null
        ? l10n.farmersDash
        : (assignment.assignedBy.isNotEmpty
              ? assignment.assignedBy
              : l10n.farmersAssignedEmpty);
    final String? assignedDetail = assignment == null
        ? null
        : l10n.farmersWoredaSupervisor;
    final String query = _search.text.trim().toLowerCase();
    final bool showAssignment =
        assignment != null &&
        (query.isEmpty ||
            assignment.daId.toLowerCase().contains(query) ||
            assignment.agent.toLowerCase().contains(query) ||
            assignedValue.toLowerCase().contains(query) ||
            woredaName.toLowerCase().contains(query) ||
            kebeleValue.toLowerCase().contains(query));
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _AssignmentCard(
                        label: l10n.farmersMyKebele,
                        value: kebeleValue,
                        detail: kebeleDetail,
                        accent: AppColors.primary,
                        iconFill: AppColors.greenBackground,
                        icon: Icons.place_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AssignmentCard(
                        label: l10n.farmersLinked,
                        value: linkedValue,
                        detail: linkedDetail,
                        accent: const Color(0xFF1D4ED8),
                        iconFill: const Color(0xFFEFF6FF),
                        icon: Icons.person_outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _AssignmentCard(
                        label: l10n.farmersEffective,
                        value: effectiveValue,
                        accent: const Color(0xFFC2410C),
                        iconFill: const Color(0xFFFFF7ED),
                        icon: Icons.calendar_today_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AssignmentCard(
                        label: l10n.farmersAssignedBy,
                        value: assignedValue,
                        detail: assignedDetail,
                        accent: const Color(0xFF7C3AED),
                        iconFill: const Color(0xFFF5F3FF),
                        icon: Icons.how_to_reg_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.farmersAssignmentHeading,
                  style: AppText.listTitle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ListenableBuilder(
                        listenable: _search,
                        builder: (BuildContext context, Widget? _) {
                          final bool filled = AppFieldStyle.hasText(
                            _search.text,
                          );
                          return TextField(
                            controller: _search,
                            onChanged: (_) => setState(() {}),
                            style: AppFieldStyle.textStyle(
                              filled,
                              fontSize: 14,
                            ),
                            decoration: AppFieldStyle.decoration(
                              filled: filled,
                              hintText: l10n.farmersAssignmentSearch,
                              prefixIcon: Icon(
                                Icons.search,
                                color: AppFieldStyle.ink(filled),
                                size: 20,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                        ),
                        border: Border.all(color: AppColors.buttonBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.tune,
                              color: AppColors.body,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.farmersAdvancedFilters,
                              style: AppText.listTitle.copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (assignment != null && showAssignment)
                  _AssignmentRecord(
                    daId: assignment.daId.isEmpty
                        ? l10n.farmersAssignedEmpty
                        : assignment.daId,
                    assignedBy: assignedValue,
                    woreda: woredaName.isEmpty
                        ? l10n.farmersAssignedEmpty
                        : woredaName,
                    kebele: kebeleValue,
                    since: assignment.effectiveDate.isEmpty
                        ? ''
                        : l10n.farmersSince(
                            assignmentDateLabel(assignment.effectiveDate),
                          ),
                    farmers: '${assignment.farmerCount}',
                    daIdLabel: l10n.farmersDaId,
                    assignedLabel: l10n.farmersAssignedBy,
                    woredaLabel: l10n.farmersWoreda,
                    kebeleLabel: l10n.farmersKebele,
                    farmersLabel: l10n.farmersFarmers,
                  )
                else if (assignment == null && _failed)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTone.card,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
                      child: Column(
                        children: <Widget>[
                          const Icon(
                            Icons.warning_amber_outlined,
                            color: AppColors.toggleOff,
                            size: 36,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.farmersCouldNotLoad,
                            textAlign: TextAlign.center,
                            style: AppText.listTitle.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.farmersCouldNotLoadBody,
                            textAlign: TextAlign.center,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: _load,
                            behavior: HitTestBehavior.opaque,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(10),
                                ),
                                border: Border.all(color: AppColors.primary),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 10,
                                ),
                                child: Text(
                                  l10n.farmersRetry,
                                  style: AppText.listTitle.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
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

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.iconFill,
    required this.icon,
    this.detail,
  });

  final String label;
  final String value;
  final String? detail;
  final Color accent;
  final Color iconFill;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(color: accent, child: const SizedBox(width: 4)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              label,
                              style: AppText.listSubtitle.copyWith(fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 28,
                              width: double.infinity,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  value,
                                  style: AppText.pageTitle.copyWith(
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                            ),
                            if (detail != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                detail!,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: iconFill,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: 36,
                          child: Icon(icon, color: accent, size: 20),
                        ),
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

class _AssignmentRecord extends StatelessWidget {
  const _AssignmentRecord({
    required this.daId,
    required this.assignedBy,
    required this.woreda,
    required this.kebele,
    required this.since,
    required this.farmers,
    required this.daIdLabel,
    required this.assignedLabel,
    required this.woredaLabel,
    required this.kebeleLabel,
    required this.farmersLabel,
  });

  final String daId;
  final String assignedBy;
  final String woreda;
  final String kebele;
  final String since;
  final String farmers;
  final String daIdLabel;
  final String assignedLabel;
  final String woredaLabel;
  final String kebeleLabel;
  final String farmersLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Column(
        children: <Widget>[
          _line(daIdLabel, daId),
          _line(assignedLabel, assignedBy),
          _line(woredaLabel, woreda),
          _line(kebeleLabel, kebele, note: since),
          _line(farmersLabel, farmers, divider: false),
        ],
      ),
    );
  }

  Widget _line(
    String label,
    String value, {
    String note = '',
    bool divider = true,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: AppColors.buttonBorder))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 110,
              child: Text(
                label,
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(value, style: AppText.listTitle.copyWith(fontSize: 14)),
                  if (note.isNotEmpty)
                    Text(
                      note,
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
