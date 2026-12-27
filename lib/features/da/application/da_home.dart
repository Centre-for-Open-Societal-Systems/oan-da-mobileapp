import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_result.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/auth_api.dart';
import '../../auth/data/local_account.dart';
import '../data/da_services.dart';

class DaHomeSnapshot {
  const DaHomeSnapshot({
    this.agentName = '',
    this.roleLabel = '',
    this.kebele = '',
    this.woreda = '',
    this.region = '',
    this.span = SummarySpan.last30,
    this.summary,
    this.plan = const <DaPlanItem>[],
  });

  final String agentName;
  final String roleLabel;
  final String kebele;
  final String woreda;
  final String region;
  final SummarySpan span;
  final DaSummary? summary;
  final List<DaPlanItem> plan;

  DaHomeSnapshot copyWith({
    String? agentName,
    String? roleLabel,
    String? kebele,
    String? woreda,
    String? region,
    SummarySpan? span,
    DaSummary? summary,
    List<DaPlanItem>? plan,
  }) {
    return DaHomeSnapshot(
      agentName: agentName ?? this.agentName,
      roleLabel: roleLabel ?? this.roleLabel,
      kebele: kebele ?? this.kebele,
      woreda: woreda ?? this.woreda,
      region: region ?? this.region,
      span: span ?? this.span,
      summary: summary ?? this.summary,
      plan: plan ?? this.plan,
    );
  }
}

final daHomeProvider = AsyncNotifierProvider<DaHomeNotifier, DaHomeSnapshot>(
  DaHomeNotifier.new,
);

/// Loads the 30-day summary and today's plan after a DA token is saved.
class DaHomeNotifier extends AsyncNotifier<DaHomeSnapshot> {
  @override
  Future<DaHomeSnapshot> build() async {
    ref.keepAlive();
    final LocalAccount? account = await ref.watch(localAccountProvider.future);
    if (account == null || account.token.isEmpty) {
      return const DaHomeSnapshot();
    }
    final String role = account.role == LocalAccount.farmerRole
        ? ''
        : account.role;
    final DaAgent? me = await _loadMe();
    final LocalAccount shown = await _keepProfile(account, me);
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final ({String from, String to}) range = dashboardRange(DateTime.now());
    final DaSummary? summary = await _activityCounts(api, range.from, range.to);
    List<DaPlanItem> plan = const <DaPlanItem>[];
    try {
      plan = planFromResponse((await api.today(date: range.to)).json);
    } on Object {
      plan = const <DaPlanItem>[];
    }
    final LocalAccount? latest = await ref.read(accountStoreProvider).read();
    if (latest == null ||
        latest.token != account.token ||
        latest.email != account.email) {
      if (latest == null || latest.token.isEmpty) {
        return const DaHomeSnapshot();
      }
      return _fromAccount(latest, role);
    }
    return _fromAccount(shown, role, summary: summary, plan: plan);
  }

  Future<DaAgent?> _loadMe() async {
    try {
      return agentFromMe(
        (await AuthApi(ref.read(apiClientProvider)).agentProfile()).json,
      );
    } on Object {
      return null;
    }
  }

  Future<LocalAccount> _keepProfile(LocalAccount account, DaAgent? me) async {
    final LocalAccount? latest = await ref.read(accountStoreProvider).read();
    if (latest == null ||
        latest.email != account.email ||
        latest.token != account.token) {
      return latest ?? account;
    }
    if (me == null) {
      return account;
    }
    final LocalAccount next = account.copyWith(
      fullName: me.name.isNotEmpty ? me.name : account.fullName,
      role: me.roleLabel.isNotEmpty ? me.roleLabel : account.role,
      kebele: me.kebele.isNotEmpty ? me.kebele : account.kebele,
      woreda: me.woreda.isNotEmpty ? me.woreda : account.woreda,
      region: me.region.isNotEmpty ? me.region : account.region,
      daId: me.daId.isNotEmpty ? me.daId : account.daId,
    );
    final bool same =
        next.fullName == account.fullName &&
        next.role == account.role &&
        next.kebele == account.kebele &&
        next.woreda == account.woreda &&
        next.region == account.region &&
        next.daId == account.daId;
    if (same) {
      return account;
    }
    try {
      await ref.read(accountStoreProvider).save(next);
    } on Object {
      return next;
    }
    return next;
  }

  DaHomeSnapshot _fromAccount(
    LocalAccount account,
    String role, {
    DaSummary? summary,
    List<DaPlanItem> plan = const <DaPlanItem>[],
  }) {
    final String storedRole = account.role == LocalAccount.farmerRole
        ? role
        : account.role;
    return DaHomeSnapshot(
      agentName: account.fullName,
      roleLabel: storedRole.isNotEmpty ? storedRole : role,
      kebele: account.kebele,
      woreda: account.woreda,
      region: account.region,
      summary: summary,
      plan: plan,
    );
  }

  /// Reloads only the summary for [span]. Today's plan stays as it is.
  Future<void> applySpan(SummarySpan span) async {
    final DaHomeSnapshot current = state.value ?? const DaHomeSnapshot();
    state = AsyncData<DaHomeSnapshot>(current.copyWith(span: span));
    final LocalAccount? account = await ref.read(localAccountProvider.future);
    if (account == null || account.token.isEmpty) {
      return;
    }
    final ({String from, String to}) range = dashboardRange(
      DateTime.now(),
      span,
    );
    final DaSummary? summary = await _activityCounts(
      DaServicesApi(ref.read(apiClientProvider)),
      range.from,
      range.to,
    );
    if (summary == null) {
      return;
    }
    final DaHomeSnapshot latest = state.value ?? current;
    state = AsyncData<DaHomeSnapshot>(latest.copyWith(summary: summary));
  }
}

/// Completed visits, follow-ups, advisories, and raised grievances.
/// A failed call leaves that count at zero.
Future<DaSummary?> _activityCounts(
  DaServicesApi api,
  String from,
  String to,
) async {
  Future<ApiResult?> completedVisits() async {
    try {
      final ApiResult result = await api.visitsAll(
        status: 'Completed',
        from: from,
        to: to,
        limit: 500,
      );
      if (!result.ok) {
        return null;
      }
      return result;
    } on Object {
      return null;
    }
  }

  Future<int> raised() async {
    try {
      final ApiResult result = await api.grievanceSummary();
      if (!result.ok) {
        return 0;
      }
      return grievanceRaisedCount(result.json);
    } on Object {
      return 0;
    }
  }

  try {
    final List<Object?> results = await Future.wait<Object?>(<Future<Object?>>[
      completedVisits(),
      raised(),
    ]);
    final ApiResult? visits = results[0] as ApiResult?;
    final int grievances = results[1] as int;
    return DaSummary(
      visitsCompleted: visits == null ? 0 : visitListTotal(visits.json),
      visitsPlanned: 0,
      tasksOpen: 0,
      tasksDone: 0,
      tasksUrgent: 0,
      tasksDueToday: 0,
      syncPending: 0,
      syncFailed: 0,
      syncConflicts: 0,
      followUpsCompleted: visits == null
          ? 0
          : completedVisitTypeCount(visits.json, 'Follow-up'),
      advisoriesCompleted: visits == null
          ? 0
          : completedVisitTypeCount(visits.json, 'Advisory'),
      grievancesRaised: grievances,
    );
  } on Object {
    return null;
  }
}
