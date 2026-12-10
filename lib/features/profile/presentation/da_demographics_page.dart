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
          .profileChangeRequests();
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
                  title: l10n.profileChangeRequests,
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
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.edit_outlined,
                                color: AppColors.primary,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.profileChangeRequests,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    visible.isEmpty
                                        ? l10n.profileChangeRequestsBody
                                        : l10n.profileChangeRequestsLead(
                                            visible.length,
                                          ),
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StatusFilter(
                              label: _filterLabel(l10n, _filter),
                              onTap: () => _pickFilter(l10n),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.buttonBorder),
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
                        for (var i = 0; i < visible.length; i++)
                          _RequestTile(
                            change: visible[i],
                            open: _open.contains(_key(visible[i])),
                            divider: i > 0,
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
    return change.name.isEmpty ? change.createdAt : change.name;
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
      child: DecoratedBox(
        decoration: AppFieldStyle.box(AppFieldStyle.hasText(label)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: AppFieldStyle.textStyle(
                  AppFieldStyle.hasText(label),
                  fontSize: 12,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: AppFieldStyle.caret,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({
    required this.change,
    required this.open,
    required this.divider,
    required this.onTap,
  });

  final DaProfileChange change;
  final bool open;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool approved = change.registryApproval.toLowerCase() == 'approved';
    final String fields = change.fields
        .map((DaFieldChange field) => _fieldLabel(l10n, field.field))
        .where((String label) => label.isNotEmpty)
        .join(', ');
    final String title = <String>[
      change.section,
      fields,
    ].where((String part) => part.isNotEmpty).join(' · ');
    final String when = change.createdAt.isEmpty
        ? ''
        : registryStamp(change.createdAt);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: open && approved ? AppColors.greenBackground : AppColors.surface,
        border: divider
            ? const Border(top: BorderSide(color: AppColors.buttonBorder))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title.isEmpty ? l10n.profileChangeRequests : title,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                  if (change.name.isNotEmpty || when.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      l10n.profileSubmittedLine(change.name, when),
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: <Widget>[
                      if (change.status.isNotEmpty)
                        _Badge(
                          label: _statusLabel(l10n, change.status),
                          color: const Color(0xFF1D4ED8),
                          fill: const Color(0xFFEFF6FF),
                        ),
                      if (change.registryApproval.isNotEmpty)
                        _Badge(
                          label: l10n.profileRegistryBadge(
                            _statusLabel(l10n, change.registryApproval),
                          ),
                          color: approved
                              ? AppColors.primary
                              : const Color(0xFFC2410C),
                          fill: approved
                              ? AppColors.greenBackground
                              : const Color(0xFFFFF7ED),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (open) _RequestDetail(change: change),
        ],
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
    final String decided = change.decidedAt.isEmpty
        ? ''
        : registryStamp(change.decidedAt);
    final String registry = <String>[
      change.registrySyncState,
      if (change.registryReference.isNotEmpty)
        'ref ${change.registryReference}',
      if (decided.isNotEmpty) decided,
    ].where((String part) => part.isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Divider(height: 1, color: AppColors.buttonBorder),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(flex: 3, child: _head(l10n.profileField)),
              Expanded(flex: 4, child: _head(l10n.profileCurrent)),
              Expanded(flex: 4, child: _head(l10n.profileRequested)),
            ],
          ),
          const SizedBox(height: 8),
          for (final DaFieldChange field in change.fields)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 3,
                    child: Text(
                      _fieldLabel(l10n, field.field),
                      style: AppText.listTitle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      field.fromValue,
                      style: AppText.listSubtitle.copyWith(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      field.toValue,
                      style: AppText.listTitle.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          if (change.reason.isNotEmpty) ...<Widget>[
            Text(l10n.profileReason, style: _label()),
            Text(
              change.reason,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 8),
          ],
          if (change.approver.isNotEmpty) ...<Widget>[
            Text(l10n.profileSupervisorDecision, style: _label()),
            Text(
              <String>[
                l10n.profileAppliedBy,
                change.approver,
                if (decided.isNotEmpty) l10n.profileOnDate(decided),
              ].join('\n'),
              style: AppText.listSubtitle.copyWith(fontSize: 12, height: 1.35),
            ),
            const SizedBox(height: 8),
          ],
          if (change.decisionNote.isNotEmpty) ...<Widget>[
            Text(l10n.profileSupervisorNote, style: _label()),
            Text(
              change.decisionNote,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 8),
          ],
          if (registry.isNotEmpty) ...<Widget>[
            Text(l10n.profileDaRegistry, style: _label()),
            Text(registry, style: AppText.listSubtitle.copyWith(fontSize: 12)),
          ],
          if (change.registryApproval.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(l10n.profileRegistryDecision, style: _label()),
            Text(
              _statusLabel(l10n, change.registryApproval),
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  TextStyle _label() {
    return AppText.listSubtitle.copyWith(fontSize: 12);
  }

  Widget _head(String label) {
    return Text(
      label.toUpperCase(),
      style: AppText.listSubtitle.copyWith(fontSize: 11),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, required this.fill});

  final String label;
  final Color color;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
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
    'education_tier' => l10n.profileEducation,
    'specialisation' => l10n.profileSpecialisation,
    _ => field.replaceAll('_', ' '),
  };
}

String _statusLabel(AppLocalizations l10n, String status) {
  return switch (status.toLowerCase()) {
    'pending' => l10n.profilePending,
    'approved' => l10n.profileApproved,
    'applied' => l10n.profileApplied,
    'changes requested' => l10n.profileChangesRequested,
    'rejected' => l10n.profileRejected,
    'cancelled' => l10n.profileCancelled,
    _ => status,
  };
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
