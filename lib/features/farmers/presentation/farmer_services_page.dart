import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/client_header.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../credit/presentation/application_page.dart';
import '../../da/data/da_services.dart';

/// Set to true to re-enable the "+ New Credit Application" button.
const bool _newCreditApplicationEnabled = false;

/// Credit applications opened from a farmer profile.
class FarmerServicesPage extends ConsumerStatefulWidget {
  const FarmerServicesPage({
    super.key,
    required this.name,
    required this.farmerId,
    required this.place,
    required this.phone,
    required this.email,
    required this.woreda,
    required this.kebele,
    this.photoUrl = '',
    this.initials = '',
    this.landSize = '',
  });

  final String name;
  final String farmerId;
  final String place;
  final String phone;
  final String email;
  final String woreda;
  final String kebele;
  final String photoUrl;
  final String initials;
  final String landSize;

  @override
  ConsumerState<FarmerServicesPage> createState() => _FarmerServicesPageState();
}

class _FarmerServicesPageState extends ConsumerState<FarmerServicesPage> {
  // Temporarily paused: this endpoint returns a 401 for A2C authentication,
  // which would otherwise prompt the user to sign in again.
  static const bool _loadCreditApplications = false;

  List<_CreditApplication> _applications = const <_CreditApplication>[];
  bool _loading = _loadCreditApplications;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_loadCreditApplications) {
      return;
    }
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
    if (widget.farmerId.isEmpty) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<DaCreditApplication> loaded = <DaCreditApplication>[];
      for (int page = 1; page <= 50; page++) {
        final ApiResult result = await api.farmerCreditApplications(
          widget.farmerId,
          page: page,
        );
        if (!mounted) {
          return;
        }
        if (!result.ok) {
          setState(() {
            _loading = false;
            _notice = result.message;
            _applications = const <_CreditApplication>[];
          });
          return;
        }
        final DaCreditApplicationPage parsed = creditApplicationsFromResponse(
          result.json,
        );
        loaded.addAll(parsed.items);
        if (!parsed.hasNext) {
          break;
        }
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _notice = null;
        _applications = <_CreditApplication>[
          for (final DaCreditApplication item in loaded) _fromApi(item),
        ];
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<_CreditApplication> applications = _applications;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: widget.name.trim().isEmpty
                ? l10n.farmerProfileServices
                : l10n.farmerServicesTitle(widget.name.trim()),
            showReadScreen: false,
          ),
          Expanded(
            child: ListView(
              key: const Key('farmer-services-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const _IconWell(asset: AppImages.sheafOfRice),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.farmerProfileServices,
                                  style: AppText.section,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.farmerServicesIntro,
                                  style: AppText.listSubtitle.copyWith(
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _FarmerBand(
                        name: widget.name,
                        farmerId: widget.farmerId,
                        place: widget.place,
                        phone: widget.phone,
                        email: widget.email,
                        photoUrl: widget.photoUrl,
                        initials: widget.initials,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const _IconWell(asset: AppImages.moneyBag),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.farmerServicesCredit,
                                  style: AppText.section.copyWith(fontSize: 16),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.farmerServicesCount(
                                    applications.length,
                                    widget.farmerId,
                                  ),
                                  style: AppText.listSubtitle.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        key: const Key('farmer-services-new-credit'),
                        onPressed: _newCreditApplicationEnabled
                            ? () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ApplicationPage(),
                                  ),
                                );
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.confirmFill,
                          foregroundColor: AppColors.onFilled,
                          minimumSize: const Size.fromHeight(48),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          textStyle: AppText.listTitle.copyWith(
                            fontSize: 16,
                            color: AppColors.onFilled,
                          ),
                        ),
                        child: Text(l10n.farmerServicesNew),
                      ),
                      if (_notice != null) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          _notice!,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            color: AppColors.visitDue,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      if (_loading)
                        const ListShimmer(
                          key: Key('farmer-services-shimmer'),
                          rows: 3,
                        )
                      else if (applications.isEmpty)
                        EmptyState(
                          icon: Icons.description_outlined,
                          title: l10n.farmerServicesEmptyTitle,
                          message: l10n.farmerServicesEmptyBody,
                        )
                      else
                        for (
                          int index = 0;
                          index < applications.length;
                          index++
                        )
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: index == applications.length - 1 ? 0 : 14,
                            ),
                            child: _ApplicationRow(
                              index: index + 1,
                              application: applications[index],
                              onView: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => _ApplicationViewPage(
                                      application: applications[index],
                                      applicant: widget.name,
                                      farmerId: widget.farmerId,
                                      woreda: widget.woreda,
                                      kebele: widget.kebele,
                                      phone: widget.phone,
                                      landSize: widget.landSize,
                                    ),
                                  ),
                                );
                              },
                            ),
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

_CreditApplication _fromApi(DaCreditApplication item) {
  final String stage = item.stage.isEmpty ? item.status : item.stage;
  return _CreditApplication(
    id: item.applicationId,
    leadId: item.leadId,
    product: item.product,
    amount: creditAmountLabel(item.loanAmount),
    bank: item.bank,
    status: item.status.isEmpty ? stage : item.status,
    stage: stage,
    applicant: item.applicant,
    mobile: '',
    gender: '',
    landSize: '',
    mainCrop: '',
    repayment: '',
    interest: '',
    submittedOn: '',
    supportingDoc: '—',
    sample: false,
  );
}

/// One application opened from the services list.
class _ApplicationViewPage extends ConsumerStatefulWidget {
  const _ApplicationViewPage({
    required this.application,
    required this.applicant,
    required this.farmerId,
    required this.woreda,
    required this.kebele,
    required this.phone,
    required this.landSize,
  });

  final _CreditApplication application;
  final String applicant;
  final String farmerId;
  final String woreda;
  final String kebele;
  final String phone;
  final String landSize;

  @override
  ConsumerState<_ApplicationViewPage> createState() =>
      _ApplicationViewPageState();
}

class _ApplicationViewPageState extends ConsumerState<_ApplicationViewPage> {
  DaCreditProfile? _profile;
  List<DaLeadCredit> _leads = const <DaLeadCredit>[];

  @override
  void initState() {
    super.initState();
    if (!widget.application.sample) {
      _load();
    }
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
    final ApiResult profile = await api.farmerCreditProfile(
      farmerId: widget.farmerId,
      applicationId: widget.application.id,
    );
    final String leadId = widget.application.leadId;
    final ApiResult? credit = leadId.isEmpty
        ? null
        : await api.farmerLeadCredit(farmerId: widget.farmerId, leadId: leadId);
    if (!mounted) {
      return;
    }
    setState(() {
      if (profile.ok) {
        _profile = creditProfileFromResponse(profile.json);
      }
      if (credit != null && credit.ok) {
        _leads = leadCreditsFromResponse(credit.json);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final _CreditApplication application = widget.application;
    final DaCreditProfile? profile = _profile;
    final String applicant = _first(<String>[
      profile?.applicant ?? '',
      application.applicant,
      widget.applicant,
    ]);
    final String status = _first(<String>[
      profile?.status ?? '',
      application.status,
    ]);
    final String amount = profile != null && profile.loanAmount > 0
        ? creditAmountLabel(profile.loanAmount)
        : application.amount;
    final String woreda = _first(<String>[
      profile?.woreda ?? '',
      widget.woreda,
    ]);
    final String kebele = _first(<String>[
      profile?.kebele ?? '',
      widget.kebele,
    ]);
    final String documents = profile == null
        ? application.supportingDoc
        : profile.supportingDocuments.isEmpty
        ? '—'
        : profile.supportingDocuments.join(', ');
    final String mobile = widget.phone.isEmpty
        ? application.mobile
        : widget.phone;
    final String land = widget.landSize.isEmpty
        ? application.landSize
        : widget.landSize;
    final List<(String, String)> details = application.sample
        ? <(String, String)>[
            (l10n.farmerServicesMobile, mobile),
            (l10n.farmerServicesGender, application.gender),
            (l10n.farmerServicesLandSize, land),
            (l10n.farmerServicesMainCrop, application.mainCrop),
            (l10n.farmerServicesRepayment, application.repayment),
            (l10n.farmerServicesInterest, application.interest),
            (l10n.farmerServicesSubmittedOn, application.submittedOn),
          ]
        : _detailRows(
            l10n,
            profile?.farmerData ?? const <String, String>{},
            mobile: widget.phone,
            land: widget.landSize,
          );
    final List<_LeadCredit> leads = application.sample
        ? _sampleLeads
        : <_LeadCredit>[
            for (final DaLeadCredit lead in _leads)
              _LeadCredit(
                id: lead.id,
                loanType: lead.loanType,
                amount: creditAmountLabel(lead.loanAmount),
                purpose: lead.purpose,
                when: creditWhenLabel(lead.createdAt, lead.createdBy),
              ),
          ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.visitView, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('farmer-application-view'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                _Card(
                  child: _GreenPanel(
                    title: l10n.farmerServicesApplication(application.id),
                    rows: <(String, String)>[
                      (l10n.farmerServicesApplicant, applicant),
                      (l10n.farmerServicesStatus, status),
                      (l10n.farmerServicesStage, application.stage),
                      (l10n.farmerServicesAmount, amount),
                      (l10n.farmerServicesProduct, application.product),
                      (l10n.farmerServicesBank, application.bank),
                      (l10n.farmerServicesWoreda, woreda),
                      (l10n.farmerServicesKebele, kebele),
                      (l10n.farmerServicesSupportingDoc, documents),
                    ],
                  ),
                ),
                if (details.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Text(
                    l10n.farmerServicesMore.toUpperCase(),
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 12,
                      color: AppColors.visitGreen,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _Card(
                    padding: const EdgeInsets.all(0),
                    child: _GreenPanel(rows: details),
                  ),
                ],
                const SizedBox(height: 12),
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const _IconWell(asset: AppImages.memo),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.farmerServicesLead,
                                  style: AppText.section.copyWith(fontSize: 16),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.farmerServicesCount(
                                    leads.length,
                                    widget.farmerId,
                                  ),
                                  style: AppText.listSubtitle.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (
                        int index = 0;
                        index < leads.length;
                        index++
                      ) ...<Widget>[
                        if (index > 0) const SizedBox(height: 12),
                        _LeadCard(lead: leads[index], l10n: l10n),
                      ],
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

class _CreditApplication {
  const _CreditApplication({
    required this.id,
    required this.product,
    required this.amount,
    required this.bank,
    required this.status,
    required this.stage,
    required this.mobile,
    required this.gender,
    required this.landSize,
    required this.mainCrop,
    required this.repayment,
    required this.interest,
    required this.submittedOn,
    required this.supportingDoc,
    this.leadId = '',
    this.applicant = '',
    this.sample = true,
  });

  final String id;
  final String leadId;
  final String applicant;
  final bool sample;
  final String product;
  final String amount;
  final String bank;
  final String status;
  final String stage;
  final String mobile;
  final String gender;
  final String landSize;
  final String mainCrop;
  final String repayment;
  final String interest;
  final String submittedOn;
  final String supportingDoc;
}

class _LeadCredit {
  const _LeadCredit({
    required this.id,
    required this.loanType,
    required this.amount,
    required this.purpose,
    required this.when,
  });

  final String id;
  final String loanType;
  final String amount;
  final String purpose;
  final String when;
}

List<_CreditApplication> _sampleApplications(AppLocalizations l10n) {
  return <_CreditApplication>[
    _CreditApplication(
      id: 'APP-2026-0001',
      product: 'Seasonal input loan',
      amount: 'ETB 78,000',
      bank: 'PB-0090',
      status: l10n.farmerServicesStatusDocument,
      stage: l10n.farmerServicesStatusDocument,
      mobile: '+251911000001',
      gender: 'Male',
      landSize: '2.5',
      mainCrop: 'Teff',
      repayment: '12',
      interest: '9.5',
      submittedOn: '2026-11-20 10:15:00',
      supportingDoc: '—',
    ),
    _CreditApplication(
      id: 'APP-2026-0002',
      product: 'Seasonal input loan',
      amount: 'ETB 78,000',
      bank: 'PB-0090',
      status: l10n.farmerServicesStatusDisbursement,
      stage: l10n.farmerServicesStatusDisbursement,
      mobile: '+251911000001',
      gender: 'Male',
      landSize: '2.5',
      mainCrop: 'Teff',
      repayment: '12',
      interest: '9.5',
      submittedOn: '2026-11-20 10:15:00',
      supportingDoc: '—',
    ),
    _CreditApplication(
      id: 'APP-2026-0003',
      product: 'Seasonal input loan',
      amount: 'ETB 78,000',
      bank: 'PB-0090',
      status: l10n.farmerServicesStatusClosed,
      stage: l10n.farmerServicesStatusClosed,
      mobile: '+251911000001',
      gender: 'Male',
      landSize: '2.5',
      mainCrop: 'Teff',
      repayment: '12',
      interest: '9.5',
      submittedOn: '2026-11-20 10:15:00',
      supportingDoc: '—',
    ),
  ];
}

String _first(List<String> values) {
  for (final String value in values) {
    if (value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  return '';
}

List<(String, String)> _detailRows(
  AppLocalizations l10n,
  Map<String, String> data, {
  required String mobile,
  required String land,
}) {
  String take(List<String> keys) {
    for (final String key in keys) {
      final String value = data[key] ?? '';
      if (value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }

  final List<(String, String)> rows = <(String, String)>[
    (
      l10n.farmerServicesMobile,
      mobile.isNotEmpty ? mobile : take(<String>['mobile', 'phone']),
    ),
    (l10n.farmerServicesGender, take(<String>['gender'])),
    (
      l10n.farmerServicesLandSize,
      land.isNotEmpty ? land : take(<String>['land_size', 'land']),
    ),
    (l10n.farmerServicesMainCrop, take(<String>['main_crop', 'crop'])),
    (
      l10n.farmerServicesRepayment,
      take(<String>['repayment', 'repayment_period']),
    ),
    (l10n.farmerServicesInterest, take(<String>['interest', 'interest_rate'])),
    (
      l10n.farmerServicesSubmittedOn,
      take(<String>['submitted_on', 'creation']),
    ),
  ];
  return rows.where(((String, String) row) => row.$2.isNotEmpty).toList();
}

const List<_LeadCredit> _sampleLeads = <_LeadCredit>[
  _LeadCredit(
    id: 'CL-000311',
    loanType: 'Input Credit',
    amount: 'ETB 50,000',
    purpose: 'Fertilizer and improved teff seed',
    when: '18 Nov 2026, 09:30 · DA Tesfaye',
  ),
  _LeadCredit(
    id: 'CL-000312',
    loanType: 'Input Credit',
    amount: 'ETB 50,000',
    purpose: 'Pesticide and hired labour',
    when: '18 Nov 2026, 09:30 · DA Tesfaye',
  ),
];

class _ApplicationRow extends StatelessWidget {
  const _ApplicationRow({
    required this.index,
    required this.application,
    required this.onView,
  });

  final int index;
  final _CreditApplication application;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 22,
          child: Text(
            '$index',
            style: AppText.listTitle.copyWith(fontSize: 16),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      application.id,
                      style: AppText.listTitle.copyWith(fontSize: 15),
                    ),
                  ),
                  _ViewButton(label: l10n.visitView, onTap: onView),
                ],
              ),
              const SizedBox(height: 8),
              _ValueBox(
                label: l10n.farmerServicesProduct,
                value: application.product,
              ),
              const SizedBox(height: 6),
              _ValueBox(
                label: l10n.farmerServicesAmount,
                value: application.amount,
              ),
              const SizedBox(height: 6),
              _ValueBox(
                label: l10n.farmerServicesBank,
                value: application.bank,
              ),
              const SizedBox(height: 8),
              Center(child: _StatusPill(label: application.status)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, required this.l10n});

  final _LeadCredit lead;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(lead.id, style: AppText.listTitle.copyWith(fontSize: 15)),
        const SizedBox(height: 8),
        _ValueBox(label: l10n.farmerServicesLoanType, value: lead.loanType),
        const SizedBox(height: 6),
        _ValueBox(label: l10n.farmerServicesAmount, value: lead.amount),
        const SizedBox(height: 6),
        _ValueBox(label: l10n.farmerServicesPurpose, value: lead.purpose),
        const SizedBox(height: 6),
        Text(lead.when, style: AppText.listSubtitle.copyWith(fontSize: 12)),
      ],
    );
  }
}

class _FarmerBand extends StatelessWidget {
  const _FarmerBand({
    required this.name,
    required this.farmerId,
    required this.place,
    required this.phone,
    required this.email,
    required this.photoUrl,
    required this.initials,
  });

  final String name;
  final String farmerId;
  final String place;
  final String phone;
  final String email;
  final String photoUrl;
  final String initials;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _Photo(photoUrl: photoUrl, initials: initials),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name, style: AppText.listTitle.copyWith(fontSize: 15)),
                  if (farmerId.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      farmerId,
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 13,
                        color: AppColors.visitGreen,
                      ),
                    ),
                  ],
                  if (place.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    _Meta(icon: Icons.place_outlined, label: place),
                  ],
                  if (phone.isNotEmpty)
                    _Meta(icon: Icons.phone_outlined, label: phone),
                  if (email.isNotEmpty)
                    _Meta(icon: Icons.mail_outline, label: email),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GreenPanel extends StatelessWidget {
  const _GreenPanel({required this.rows, this.title});

  final String? title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (title != null) ...<Widget>[
              Text(
                title!.toUpperCase(),
                style: AppText.listSubtitle.copyWith(
                  fontSize: 12,
                  color: AppColors.visitGreen,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 10),
            ],
            for (int index = 0; index < rows.length; index++)
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        rows[index].$1.toUpperCase(),
                        style: AppText.listSubtitle.copyWith(
                          fontSize: 12,
                          color: AppColors.visitGreen,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        rows[index].$2,
                        textAlign: TextAlign.right,
                        style: AppText.listTitle.copyWith(
                          fontSize: 13,
                          color: AppColors.visitGreen,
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

class _ValueBox extends StatelessWidget {
  const _ValueBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: Border.all(color: AppColors.homeCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: <Widget>[
            Text(
              '$label: ',
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
            Expanded(
              child: Text(
                value,
                style: AppText.listTitle.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: AppColors.warningAction),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            fontSize: 12,
            color: AppColors.warningAction,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ViewButton extends StatelessWidget {
  const _ViewButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          border: Border.all(color: AppColors.visitGreen),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.remove_red_eye_outlined,
                size: 14,
                color: AppColors.visitGreen,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  color: AppColors.visitGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconWell extends StatelessWidget {
  const _IconWell({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset(asset, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.photoUrl, required this.initials});

  final String photoUrl;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final Widget letters = DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.confirmFill,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Text(
            initials,
            style: AppText.listTitle.copyWith(
              color: AppColors.onFilled,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
    if (photoUrl.isEmpty) {
      return letters;
    }
    return ClipOval(
      child: Image.network(
        photoUrl,
        headers: ClientHeader.forUrl(photoUrl),
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
          return letters;
        },
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 15, color: AppColors.visitGreen),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(
                fontSize: 13,
                color: AppColors.visitGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}
