import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';

/// Identity fields from `GET /v1/da-services/profile/my_profile`.
class DaDemographicsPage extends ConsumerStatefulWidget {
  const DaDemographicsPage({super.key, this.profile});

  final DaOwnProfile? profile;

  @override
  ConsumerState<DaDemographicsPage> createState() => _DaDemographicsPageState();
}

class _DaDemographicsPageState extends ConsumerState<DaDemographicsPage> {
  DaOwnProfile? _profile;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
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
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .myProfile();
      if (!mounted || !result.ok) {
        return;
      }
      final DaOwnProfile? profile = daOwnProfileFromResponse(result.json);
      if (profile == null) {
        return;
      }
      setState(() => _profile = profile);
    } on Object {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DaOwnProfile? profile = _profile;
    String show(String value) {
      final String label = profileLabel(value);
      return label.isEmpty ? l10n.farmerProfileDash : label;
    }

    final String year = profile == null || profile.birthYearEc == 0
        ? l10n.farmerProfileDash
        : '${profile.birthYearEc}';
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: pageBackground(context),
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.profileMine,
                  backgroundColor: pageBackground(context),
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
                const Divider(height: 1, color: AppColors.buttonBorder),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              key: const Key('da-demographics-list'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.greenBackground,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: 36,
                                child: Icon(
                                  Icons.person_outline,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.profileDemographics,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.profileEditingNote,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!_editing)
                              GestureDetector(
                                onTap: () => setState(() => _editing = true),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Text(
                                    l10n.editAction,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 14,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.profilePhoto,
                          style: AppText.listTitle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        _PhotoDrop(photoUrl: profile?.photoUrl ?? ''),
                        const SizedBox(height: 16),
                        _ValueField(
                          label: l10n.profileSalutation,
                          value: show(profile?.salutation ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profileGivenName,
                          value: show(profile?.firstName ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profileFatherName,
                          value: show(profile?.fatherName ?? ''),
                        ),
                        _ValueField(
                          label: l10n.farmerProfileFayda,
                          value: show(profile?.faydaId ?? ''),
                        ),
                        _ValueField(
                          label: l10n.gender,
                          value: show(profile?.gender ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profileMarital,
                          value: show(profile?.maritalStatus ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profileBirthMonth,
                          value: show(profile?.birthMonthName ?? ''),
                        ),
                        _ValueField(label: l10n.profileBirthYear, value: year),
                        _ValueField(
                          label: l10n.phoneNumber,
                          value: show(profile?.mobile ?? ''),
                        ),
                        _ValueField(
                          label: l10n.email,
                          value: show(profile?.email ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profilePosition,
                          value: show(profile?.position ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profileSpecialisation,
                          value: show(profile?.specialisation ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profileCountry,
                          value: show(profile?.country ?? ''),
                        ),
                        _ValueField(
                          label: l10n.profileRegion,
                          value: show(profile?.regionName ?? ''),
                        ),
                        _ValueField(
                          label: l10n.farmerProfileZone,
                          value: show(profile?.zoneName ?? ''),
                        ),
                        _ValueField(
                          label: l10n.farmerProfileWoreda,
                          value: show(profile?.woredaName ?? ''),
                        ),
                        _ValueField(
                          label: l10n.farmerProfileKebele,
                          value: show(profile?.kebeleName ?? ''),
                        ),
                        AppButton(
                          label: l10n.beneficiariesAddAction,
                          onPressed: _editing
                              ? () => setState(() => _editing = false)
                              : null,
                        ),
                        const SizedBox(height: AppButton.gap),
                        AppButton.secondary(
                          label: l10n.cancel,
                          onPressed: _editing
                              ? () => setState(() => _editing = false)
                              : null,
                        ),
                        const SizedBox(height: 8),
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

class DaChangeRequestsPage extends ConsumerStatefulWidget {
  const DaChangeRequestsPage({super.key});

  @override
  ConsumerState<DaChangeRequestsPage> createState() =>
      _DaChangeRequestsPageState();
}

class _DaChangeRequestsPageState extends ConsumerState<DaChangeRequestsPage> {
  List<DaProfileChange> _changes = const <DaProfileChange>[];
  String? _filter;
  final Set<String> _open = <String>{};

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
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .profileChangeRequests(userId: registryUserId(account.serverBody));
      if (!mounted || !result.ok) {
        return;
      }
      setState(() => _changes = daChangeRequestsFromResponse(result.json));
    } on Object {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<DaProfileChange> visible = <DaProfileChange>[
      for (final DaProfileChange change in _changes)
        if (_filter == null || change.matchesStatus(_filter!)) change,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.profileMine,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
                const Divider(height: 1, color: AppColors.buttonBorder),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              key: const Key('change-requests-list'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const _SectionIcon(icon: Icons.edit_outlined),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.profileChangeRequests,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.profileChangeRequestsBody,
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
                      ),
                      const Divider(height: 1, color: AppColors.buttonBorder),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                        child: _StatusFilter(
                          label: _filterLabel(l10n, _filter),
                          onTap: () => _pickFilter(l10n),
                        ),
                      ),
                      if (visible.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 36, 24, 40),
                          child: Column(
                            children: <Widget>[
                              const Icon(
                                Icons.add_card_outlined,
                                color: AppColors.toggleOff,
                                size: 36,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.profileNoChanges,
                                textAlign: TextAlign.center,
                                style: AppText.listTitle.copyWith(fontSize: 16),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.profileChangeRequestsHint,
                                textAlign: TextAlign.center,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                          child: Column(
                            children: <Widget>[
                              for (
                                var i = 0;
                                i < visible.length;
                                i++
                              ) ...<Widget>[
                                if (i > 0) const SizedBox(height: 10),
                                _RequestCard(
                                  change: visible[i],
                                  open: _open.contains(_key(visible[i])),
                                  onTap: () {
                                    final String key = _key(visible[i]);
                                    setState(() {
                                      if (!_open.add(key)) {
                                        _open.remove(key);
                                      }
                                    });
                                  },
                                ),
                              ],
                            ],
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

  String _key(DaProfileChange change) {
    return '${change.name}|${change.createdAt}|${change.section}';
  }

  String _filterLabel(AppLocalizations l10n, String? filter) {
    return switch (filter) {
      'Pending' => l10n.profilePending,
      'Approved' => l10n.profileApproved,
      'Applied' => l10n.profileApplied,
      'Changes requested' => l10n.profileChangesRequested,
      'Rejected' => l10n.profileRejected,
      'Cancelled' => l10n.profileCancelled,
      _ => l10n.profileAllStatuses,
    };
  }

  Future<void> _pickFilter(AppLocalizations l10n) async {
    const List<String?> options = <String?>[
      null,
      'Pending',
      'Approved',
      'Applied',
      'Changes requested',
      'Rejected',
      'Cancelled',
    ];
    final String? chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              for (final String? option in options)
                ListTile(
                  title: Text(
                    _filterLabel(l10n, option),
                    style: AppText.listTitle,
                  ),
                  onTap: () => Navigator.of(context).pop(option ?? ''),
                ),
            ],
          ),
        );
      },
    );
    if (!mounted || chosen == null) {
      return;
    }
    setState(() => _filter = chosen.isEmpty ? null : chosen);
  }
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.label, required this.onTap});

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
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(color: AppColors.homeCardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 15,
                    color: AppColors.fieldPlaceholder,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.fieldPlaceholder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionIcon extends StatelessWidget {
  const _SectionIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: SizedBox.square(
        dimension: 42,
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.change,
    required this.open,
    required this.onTap,
  });

  final DaProfileChange change;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = _requestTitle(l10n, change);
    final String when = change.createdAt.isEmpty
        ? ''
        : _submittedAt(change.createdAt);
    final String badge = _badgeLabel(l10n, change);
    final Color badgeColor = _waiting(change)
        ? AppColors.warningAction
        : _approved(change)
        ? AppColors.primary
        : AppColors.priceDown;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.homeCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SectionIcon(icon: _sectionIcon(change.section)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                title.isEmpty
                                    ? l10n.profileChangeRequests
                                    : title,
                                style: AppText.listTitle.copyWith(fontSize: 16),
                              ),
                            ),
                            Icon(
                              open
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.fieldPlaceholder,
                            ),
                          ],
                        ),
                        if (change.name.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            change.name,
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                        ],
                        if (when.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            l10n.profileSubmittedAt(when),
                            style: AppText.listSubtitle.copyWith(fontSize: 13),
                          ),
                        ],
                        if (badge.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          _OutlineBadge(label: badge, color: badgeColor),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (open) ...<Widget>[
              const SizedBox(height: 10),
              _RequestDetail(change: change),
            ],
          ],
        ),
      ),
    );
  }
}

class _RequestDetail extends StatelessWidget {
  const _RequestDetail({required this.change});

  final DaProfileChange change;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String decision = _decisionLabel(l10n, change);
    final String registry = change.registrySyncState.isNotEmpty
        ? change.registrySyncState
        : change.registryApproval;
    final String dash = l10n.farmerProfileDash;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.homeBackground,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: Column(
          children: <Widget>[
            for (final DaFieldChange field in change.fields) ...<Widget>[
              _DetailRow(
                label: l10n.profileField,
                value: _fieldLabel(l10n, field.field),
              ),
              _DetailRow(
                label: l10n.profileCurrentValue,
                value: field.fromValue.isEmpty ? dash : field.fromValue,
              ),
              _DetailRow(
                label: l10n.profileRequestedValue,
                value: field.toValue.isEmpty ? dash : field.toValue,
              ),
            ],
            if (change.reason.isNotEmpty)
              _DetailRow(
                label: l10n.profileSubmissionReason,
                value: change.reason,
              ),
            if (decision.isNotEmpty)
              _DetailRow(
                label: l10n.profileDecision,
                value: decision,
                valueColor: _waiting(change)
                    ? AppColors.warningAction
                    : AppTone.ink,
              ),
            if (registry.isNotEmpty)
              _DetailRow(
                label: l10n.profileRegistryStatus,
                value: registry,
                valueColor: registry.toLowerCase().contains('not sent')
                    ? const Color(0xFF1D4ED8)
                    : AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 5,
            child: Text(
              label.toUpperCase(),
              style: AppText.listSubtitle.copyWith(
                fontSize: 11,
                letterSpacing: 0.2,
                color: AppColors.body,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppText.listTitle.copyWith(
                fontSize: 14,
                color: valueColor ?? AppTone.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutlineBadge extends StatelessWidget {
  const _OutlineBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: color),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

String _fieldLabel(AppLocalizations l10n, String field) {
  return switch (field) {
    'mobile' || 'alternate_mobile' => l10n.phoneNumber,
    'email' => l10n.email,
    'education_tier' || 'education_level' => l10n.profileEducation,
    'specialisation' => l10n.profileSpecialisation,
    'name' => l10n.profileGivenName,
    'title' => l10n.profileCertificateName,
    'relationship' => l10n.profileRelationship,
    'date_of_birth' => l10n.profileDateOfBirth,
    'issued_on' => l10n.profileIssueDate,
    _ => field.replaceAll('_', ' '),
  };
}

String _statusLabel(AppLocalizations l10n, String status) {
  return switch (status.toLowerCase()) {
    'pending' => l10n.profileWaitingDecision,
    'approved' => l10n.profileApproved,
    'applied' => l10n.profileApplied,
    'changes requested' => l10n.profileChangesRequested,
    'rejected' => l10n.profileRejected,
    'cancelled' => l10n.profileCancelled,
    _ => status,
  };
}

String _requestTitle(AppLocalizations l10n, DaProfileChange change) {
  final String section = _sectionLabel(l10n, change.section);
  final String topic = _topicLabel(l10n, change);
  return <String>[
    section,
    topic,
  ].where((String part) => part.isNotEmpty).join(' · ');
}

String _sectionLabel(AppLocalizations l10n, String section) {
  final String lower = section.toLowerCase();
  if (lower.contains('qualif') ||
      lower.contains('education') ||
      lower.contains('certificate')) {
    return l10n.profileQualification;
  }
  return section;
}

String _topicLabel(AppLocalizations l10n, DaProfileChange change) {
  if (change.section.toLowerCase().contains('family')) {
    return l10n.profileFamilyMember;
  }
  if (change.fields.isEmpty) {
    return '';
  }
  return _fieldLabel(l10n, change.fields.first.field);
}

IconData _sectionIcon(String section) {
  final String lower = section.toLowerCase();
  if (lower.contains('family')) {
    return Icons.groups_outlined;
  }
  if (lower.contains('contact') ||
      lower.contains('phone') ||
      lower.contains('email')) {
    return Icons.phone_outlined;
  }
  if (lower.contains('qualif') ||
      lower.contains('education') ||
      lower.contains('certificate')) {
    return Icons.school_outlined;
  }
  return Icons.edit_outlined;
}

String _badgeLabel(AppLocalizations l10n, DaProfileChange change) {
  if (change.statusLabel.isNotEmpty) {
    return change.statusLabel;
  }
  return _statusLabel(l10n, change.status);
}

String _decisionLabel(AppLocalizations l10n, DaProfileChange change) {
  if (change.decisionNote.isNotEmpty) {
    return change.decisionNote;
  }
  return _badgeLabel(l10n, change);
}

bool _waiting(DaProfileChange change) {
  final String text = '${change.status} ${change.statusLabel}'.toLowerCase();
  return text.contains('pending') || text.contains('waiting');
}

bool _approved(DaProfileChange change) {
  final String text = '${change.status} ${change.registryApproval}'
      .toLowerCase();
  return text.contains('approved') || text.contains('applied');
}

/// `15 Dec 2026 at 05:49` from a registry timestamp.
String _submittedAt(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return raw;
  }
  final DateTime time = parsed.toLocal();
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final String clock =
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  return '${time.day} ${months[time.month - 1]} ${time.year} at $clock';
}

class _PhotoDrop extends StatelessWidget {
  const _PhotoDrop({required this.photoUrl});

  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    if (photoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: SizedBox(
          width: double.infinity,
          height: 180,
          child: Image.network(
            photoUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 180,
            errorBuilder: (BuildContext context, Object _, StackTrace? _) {
              return _placeholder(context);
            },
          ),
        ),
      );
    }
    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return CustomPaint(
      painter: const _DashedBorderPainter(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        child: Column(
          children: <Widget>[
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.greenBackground,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 64,
                child: Icon(Icons.person, color: AppColors.primary, size: 34),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.profilePhotoDrop,
              textAlign: TextAlign.center,
              style: AppText.listTitle.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.profilePhotoHint,
              textAlign: TextAlign.center,
              style: AppText.listSubtitle.copyWith(fontSize: 12, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    );
    final Path path = Path()..addRRect(rect);
    final Paint paint = Paint()
      ..color = AppColors.toggleOff
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    const double dash = 5;
    const double gap = 4;
    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = distance + dash;
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ValueField extends StatelessWidget {
  const _ValueField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final String trimmed = value.trim();
    final bool filled = trimmed.isNotEmpty && trimmed != '—' && trimmed != '-';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: AppText.listTitle.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: AppFieldStyle.box(filled),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: AppFieldStyle.textStyle(filled, fontSize: 15),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
