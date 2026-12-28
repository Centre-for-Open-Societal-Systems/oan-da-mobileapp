/// Gateway host and paths. Override the host with `--dart-define=API_BASE_URL=...`.
abstract final class ApiEndpoints {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://a2c-develop-gateway.oanstaging.com',
  );

  static const String register = '/v1/auth/register';
  static const String login = '/v1/auth/login';
  static const String catalogProducts = '/v1/catalog/products';
  static const String notifications = '/v1/notifications';
  static const String markNotificationsRead = '/v1/notifications/read';

  /// Consent portal. Not a development-agent host.
  static const String consentBaseUrl = String.fromEnvironment(
    'CONSENT_API_BASE_URL',
    defaultValue: 'https://a2c-development.oanstaging.com',
  );

  /// Older grievance proxy. Not a development-agent host.
  static const String grievanceBaseUrl = String.fromEnvironment(
    'GRIEVANCE_API_BASE_URL',
    defaultValue: 'https://grievance-dev.oanstaging.com',
  );

  static const String consentFarmers = '/api/proxy/v1/consent/farmers';
  static const String consentOtp = '/api/proxy/v1/consent/otp';
  static const String consentOtpVerify = '/api/proxy/v1/consent/otp/verify';
  static const String consentReasons = '/api/proxy/v1/consent/reasons';
  static const String consentAllowedFields =
      '/api/proxy/v1/consent/allowed-fields';
  static const String consentRequests = '/api/proxy/v1/consent/requests';
  static const String authLogin = '/api/auth/login';
  static const String authRefresh = '/api/auth/refresh';
  static const String proxyApplications = '/api/proxy/v1/applications';
  static const String proxyProfile = '/api/proxy/v1/me/profile';
  static const String proxyDashboard = '/api/proxy/v1/me/dashboard';
  static const String proxyPassword = '/api/proxy/v1/me/password';
  static const String proxyCatalogProducts = '/api/proxy/v1/catalog/products';
  static const String loanMetadata = '/api/proxy/v1/loan-applications/metadata';
  static const String grievances = '/api/proxy/api/v1/grievances';
  static const String administrativeAreas =
      '/api/proxy/api/v1/administrative-areas';
  static const String serviceProviders = '/api/proxy/api/v1/service-providers';

  /// Development-agent host. `development` is the default.
  /// Pass `--dart-define=DA_ENV=staging` to use staging.
  static const String daDevelopmentBaseUrl =
      'https://da-app.development.oanstaging.com';

  static const String daStagingBaseUrl =
      'https://da-services.qa.oanstaging.com';

  /// Notification read-all is served by the QA app host.
  static const String daAppQaBaseUrl = 'https://da-app.qa.oanstaging.com';

  static const String daEnvironment = String.fromEnvironment(
    'DA_ENV',
    defaultValue: 'development', //staging    development
  );

  static const String daBaseUrl = daEnvironment == 'staging'
      ? daStagingBaseUrl
      : daDevelopmentBaseUrl;

  static const String daRegistryBaseUrl = daBaseUrl;
  static const String daAppBaseUrl = daBaseUrl;

  static const String daSsoLogin = '/v1/da-services/sso/login';
  static const String daMe = '/v1/da-services/me';
  static const String daProfileMe = '/v1/da-services/profile/me';
  static const String daMyProfile = '/v1/da-services/profile/my_profile';
  static const String daProfileChangeRequests =
      '/v1/da-services/profile/change-requests';
  static const String daProfileUploads = '/v1/da-services/profile/uploads';
  static const String daProfileCertificates =
      '/v1/da-services/profile/certificates';
  static const String daPasswordChange = '/v1/da-services/password/change';
  static const String daPasswordChangeVerify =
      '/v1/da-services/password/change/verify';
  static const String daPasswordForgot = '/v1/da-services/password/forgot';
  static const String daPasswordVerify = '/v1/da-services/password/verify';
  static const String daKnowledgeCategories =
      '/v1/da-services/knowledge-base/categories';
  static const String daKnowledgeArticles =
      '/v1/da-services/knowledge-base/articles';
  static const String daKnowledgeVideos =
      '/v1/da-services/knowledge-base/videos';
  static const String daNotifications = '/v1/da-services/notifications';
  static const String daNotificationsReadAll =
      '/v1/da-services/notifications/read-all';
  static const String daBroadcast = '/v1/da-services/notifications/broadcast';
  static const String daBroadcasts = '/v1/da-services/broadcasts';
  static const String daDocuments = '/v1/da-services/documents';

  static String daNotificationRead(String id) {
    return '$daNotifications/${Uri.encodeComponent(id)}/read';
  }

  static String daDocument(String id) {
    return '$daDocuments/${Uri.encodeComponent(id)}';
  }

  static String daKnowledgeArticle(String name) {
    return '$daKnowledgeArticles/${Uri.encodeComponent(name)}';
  }

  static const String daDashboardToday = '/v1/da-services/dashboard/today';
  static const String daAttendancePunches =
      '/v1/da-services/attendance-punches';
  static const String daAttendanceToday =
      '/v1/da-services/attendance-punches/today';
  static const String daVisits = '/v1/da-services/visits';
  static const String daGatherings = '/v1/da-services/gatherings';

  static String daGathering(String name) {
    return '$daGatherings/${Uri.encodeComponent(name)}';
  }

  static String daVisit(String name) {
    return '/v1/da-services/visits/${Uri.encodeComponent(name)}';
  }

  static String daVisitCancel(String name) {
    return '${daVisit(name)}/cancel';
  }

  static String daVisitStart(String name) {
    return '${daVisit(name)}/start';
  }

  static String daVisitSubmit(String name) {
    return '${daVisit(name)}/submit';
  }

  static String daVisitReschedule(String name) {
    return '${daVisit(name)}/reschedule';
  }

  static const String daFarmers = '/v1/da-services/farmers';
  static const String daBeneficiarySegments =
      '/v1/da-services/beneficiary-segments';
  static const String daFarmerBeneficiaries =
      '/v1/da-services/farmer-beneficiaries';
  static const String daAdvisors = '/v1/da-services/advisors';

  static String daAdvisor(String id) {
    return '$daAdvisors/${Uri.encodeComponent(id)}';
  }

  static const String daMasterData = '/v1/da-services/get_master_data';
  static const String daAssignmentMe = '/v1/da-services/assignments/me';
  static const String daAssignments = '/v1/da-services/assignments';
  static const String daFarmerAssignments =
      '/v1/da-services/farmer-assignments';
  static const String daAgents = '/v1/da-services/da-agents';
  static const String daMyTeam = '/v1/da-services/agents/my-team';
  static const String daMyTeamTree = '/v1/da-services/agents/my-team/tree';
  static const String daSurveys = '/v1/da-services/surveys';
  static const String daGrievances = '/v1/da-services/grievances';
  static const String daGrievanceSummary = '/v1/da-services/grievances/summary';

  static String daGrievance(String ticketId) {
    return '$daGrievances/${Uri.encodeComponent(ticketId)}';
  }

  static String daGrievanceTimeline(String ticketId) {
    return '${daGrievance(ticketId)}/timeline';
  }

  static String daGrievanceAttachments(String ticketId) {
    return '${daGrievance(ticketId)}/attachments';
  }

  static String daGrievanceAttachmentView(
    String ticketId,
    String attachmentId,
  ) {
    return '${daGrievanceAttachments(ticketId)}/${Uri.encodeComponent(attachmentId)}/view';
  }

  static const String daGrievanceOptions = '/v1/da-services/grievances/options';

  static const String daCropSownIntake =
      '/v1/da-services/crop-sown/intake-form';

  /// Crop sown intake forms.
  static const String daCropSownForms = '/v1/da-services/get_all_intake_forms';

  /// Registry intake schema and section save for a crop sown form.
  static const String daRegistryIntakeForm =
      '/v1/da-services/registry_intake_form';

  /// Finalizes a registry intake submission.
  static const String daRegistryIntakeFinalize =
      '/v1/da-services/registry_intake_form/finalize';

  static const String daCropSownGeo =
      '/v1/da-services/crop-sown/geo-level-values';
  static const String daLivestockGeo =
      '/v1/da-services/livestock/geo-level-values';
  static const String daLivestockIntake =
      '/v1/da-services/livestock/intake-form';

  static String daFarmerCrops(String farmerId) {
    return '/v1/da-services/farmers/${Uri.encodeComponent(farmerId)}/crops';
  }

  static String daFarmerProfile(String farmerId) {
    return '${_daFarmer(farmerId)}/profile';
  }

  /// Full registry record used by the farmer detail page. [farmerId] is the UUID.
  static String daFarmerDetails(String farmerId) {
    return '${_daFarmer(farmerId)}/details';
  }

  static String daFarmerPlots(String farmerId) {
    return '${_daFarmer(farmerId)}/plots';
  }

  /// Land and plots for one farmer. [farmerId] is the internal record id.
  static String daFarmerLandDetails(String farmerId) {
    return '${_daFarmer(farmerId)}/land_details';
  }

  static String daFarmerVisits(String farmerId) {
    return '${_daFarmer(farmerId)}/visits';
  }

  static String daFarmerUpdateStatus(String farmerId) {
    return '${_daFarmer(farmerId)}/update-status';
  }

  static String daFarmerPhoto(String farmerId) {
    return '${_daFarmer(farmerId)}/photo';
  }

  static String daFarmerLivestock(String farmerId) {
    return '${_daFarmer(farmerId)}/livestock';
  }

  static String daFarmerDocuments(String farmerId) {
    return '${_daFarmer(farmerId)}/documents';
  }

  static String daFarmerAttachments(String farmerId) {
    return '${_daFarmer(farmerId)}/attachments';
  }

  static String daFarmerAdvisory(String farmerId) {
    return '${_daFarmer(farmerId)}/advisory';
  }

  static String daFarmerCreditApplications(String farmerId) {
    return '${_daFarmer(farmerId)}/credit-applications';
  }

  static String daFarmerCreditProfile(String farmerId, String applicationId) {
    return '${daFarmerCreditApplications(farmerId)}/${Uri.encodeComponent(applicationId)}/full-profile';
  }

  static String daFarmerLeadCredit(String farmerId, String leadId) {
    return '${_daFarmer(farmerId)}/leads/${Uri.encodeComponent(leadId)}/credit-info';
  }

  static String _daFarmer(String farmerId) {
    return '$daFarmers/${Uri.encodeComponent(farmerId)}';
  }
}
