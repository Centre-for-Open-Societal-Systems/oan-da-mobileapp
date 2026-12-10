import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';

/// Offline home content for the development-agent dashboard.
class HomeDashboard {
  const HomeDashboard({
    required this.searchHint,
    required this.notificationsLabel,
    required this.profileLabel,
    required this.agentName,
    required this.agentPlace,
    required this.agentKebele,
    required this.season,
    required this.summaryTitle,
    required this.stats,
    required this.planTitle,
    required this.viewCalendar,
    required this.planEmptyTitle,
    required this.planEmptyBody,
    required this.actionsTitle,
    required this.actions,
    required this.servicesTitle,
    required this.services,
    required this.searchEmpty,
  });

  factory HomeDashboard.from(AppLocalizations l10n) {
    return HomeDashboard(
      searchHint: l10n.searchHere,
      notificationsLabel: l10n.notifications,
      profileLabel: l10n.profile,
      agentName: l10n.agentName,
      agentPlace: l10n.agentPlace,
      agentKebele: l10n.agentKebele,
      season: l10n.meherSeason,
      summaryTitle: l10n.summaryLast30,
      stats: <SummaryStat>[
        SummaryStat(
          id: 'visits',
          asset: AppImages.homeDaVisit,
          value: '0',
          label: l10n.homeVisitsCompleted,
        ),
        SummaryStat(
          id: 'followups',
          asset: AppImages.homeStartFarmVisit,
          value: '0',
          label: l10n.homeFollowUpsCompleted,
        ),
        SummaryStat(
          id: 'advisories',
          asset: AppImages.homeDaTask,
          value: '0',
          label: l10n.homeAdvisoriesCompleted,
        ),
        SummaryStat(
          id: 'grievances',
          asset: AppImages.homeGrievances,
          value: '0',
          label: l10n.homeRaisedGrievances,
        ),
      ],
      planTitle: l10n.todaysPlan,
      viewCalendar: l10n.viewCalendar,
      planEmptyTitle: l10n.nothingPlanned,
      planEmptyBody: l10n.planEmptyBody,
      actionsTitle: l10n.agentQuickActions,
      actions: <AgentAction>[
        AgentAction(
          id: 'crop',
          asset: AppImages.homeCropSown,
          title: l10n.submitCropReport,
          subtitle: l10n.submitCropReportHint,
        ),
        AgentAction(
          id: 'livestock',
          asset: AppImages.homeLivestock,
          title: l10n.submitLivestockReport,
          subtitle: l10n.submitLivestockReportHint,
        ),
        AgentAction(
          id: 'visit',
          asset: AppImages.homeStartFarmVisit,
          title: l10n.startFarmVisit,
          subtitle: l10n.startFarmVisitHint,
        ),
        AgentAction(
          id: 'sync',
          asset: AppImages.homeSyncQueue,
          title: l10n.syncQueue,
          subtitle: l10n.syncQueueHint,
        ),
      ],
      servicesTitle: l10n.yourServices,
      services: <AgentService>[
        AgentService(
          id: 'farmers',
          asset: AppImages.daMyFarmers,
          label: l10n.myFarmers,
        ),
        AgentService(
          id: 'beneficiaries',
          asset: AppImages.daModelFarmers,
          label: l10n.beneficiaries,
        ),
        AgentService(
          id: 'grievances',
          asset: AppImages.daGrievances,
          label: l10n.grievances,
        ),
        AgentService(
          id: 'teams',
          asset: AppImages.daMyTeams,
          label: l10n.myTeams,
        ),
        AgentService(
          id: 'knowledge',
          asset: AppImages.daKnowledge,
          label: l10n.knowledge,
        ),
        AgentService(
          id: 'broadcast',
          asset: AppImages.daBroadcast,
          label: l10n.broadcast,
        ),
        AgentService(
          id: 'survey',
          asset: AppImages.daSurvey,
          label: l10n.survey,
        ),
      ],
      searchEmpty: l10n.homeSearchEmpty,
    );
  }

  final String searchHint;
  final String notificationsLabel;
  final String profileLabel;
  final String agentName;
  final String agentPlace;
  final String agentKebele;
  final String season;
  final String summaryTitle;
  final List<SummaryStat> stats;
  final String planTitle;
  final String viewCalendar;
  final String planEmptyTitle;
  final String planEmptyBody;
  final String actionsTitle;
  final List<AgentAction> actions;
  final String servicesTitle;
  final List<AgentService> services;
  final String searchEmpty;
}

class SummaryStat {
  const SummaryStat({
    required this.id,
    required this.asset,
    required this.value,
    required this.label,
    this.detail = '',
    this.alert = false,
  });

  final String id;
  final String asset;
  final String value;
  final String label;
  final String detail;
  final bool alert;

  SummaryStat copyWith({String? value, String? detail, bool? alert}) {
    return SummaryStat(
      id: id,
      asset: asset,
      value: value ?? this.value,
      detail: detail ?? this.detail,
      label: label,
      alert: alert ?? this.alert,
    );
  }
}

class AgentAction {
  const AgentAction({
    required this.id,
    required this.asset,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final String asset;
  final String title;
  final String subtitle;
}

class AgentService {
  const AgentService({
    required this.id,
    required this.asset,
    required this.label,
    this.badge,
  });

  final String id;
  final String asset;
  final String label;
  final int? badge;
}
