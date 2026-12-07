import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';

/// Directory card opened from View on an advisor row.
///
/// A signed-in session loads `GET /advisors/{id}`. Call and email stay in the app.
class AdvisorDetailPage extends ConsumerStatefulWidget {
  const AdvisorDetailPage({super.key, this.advisor, this.openExternal});

  final DaExpert? advisor;

  /// Opens `tel:` and `mailto:` links. Tests pass a stand-in for the dialer and mail app.
  final Future<void> Function(Uri uri)? openExternal;

  @override
  ConsumerState<AdvisorDetailPage> createState() => _AdvisorDetailPageState();
}

class _AdvisorDetailPageState extends ConsumerState<AdvisorDetailPage> {
  DaExpert? _advisor;

  @override
  void initState() {
    super.initState();
    _advisor = widget.advisor;
    _load();
  }

  Future<void> _load() async {
    final String id = widget.advisor?.daId ?? '';
    if (id.isEmpty) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .advisor(id);
      if (!mounted || !result.ok) {
        return;
      }
      final DaExpert? loaded = advisorFromResponse(result.json);
      if (loaded == null) {
        return;
      }
      setState(() => _advisor = loaded);
    } on Object {
      return;
    }
  }

  Future<void> _open(Uri? uri) async {
    if (uri == null) {
      return;
    }
    final Future<void> Function(Uri uri)? opener = widget.openExternal;
    if (opener != null) {
      await opener(uri);
      return;
    }
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DaExpert? advisor = _advisor;
    final String name = advisor == null
        ? l10n.teamAdvisorName
        : advisor.fullName;
    final String code = advisor == null ? l10n.teamAdvisorCode : advisor.daId;
    final String initials = advisor == null
        ? l10n.teamInitials
        : _initials(advisor.fullName);
    final String status = advisor == null
        ? l10n.teamActive
        : advisor.activeStatus.toLowerCase() == 'active'
        ? l10n.teamActive
        : advisor.activeStatus;
    final String statusValue = advisor == null
        ? l10n.teamStatusValue
        : advisor.availability.isEmpty
        ? status
        : '$status • ${advisor.availability}';
    final String phone = advisor == null
        ? l10n.teamPhoneValue
        : advisor.phone.trim();
    final String email = advisor == null
        ? l10n.teamEmailValue
        : advisor.email.trim();
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.teamViewDetails, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('advisor-detail-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: <Widget>[
                        DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AppColors.greenBackground,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(
                            dimension: 44,
                            child: Center(
                              child: Text(
                                initials,
                                style: AppText.listTitle.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                name,
                                style: AppText.listTitle.copyWith(fontSize: 15),
                              ),
                              Text(
                                code,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(20),
                            ),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: Text(
                              status,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Column(
                    children: <Widget>[
                      _Field(
                        label: l10n.teamExpertise,
                        value: advisor == null
                            ? l10n.teamExpertiseValue
                            : _shown(advisor.specialisation),
                      ),
                      _Field(
                        label: l10n.teamMoaUnit,
                        value: advisor == null
                            ? l10n.teamUnitValue
                            : _shown(advisor.unit),
                      ),
                      _Field(
                        label: l10n.teamRegion,
                        value: advisor == null
                            ? l10n.teamRegionValue
                            : _shown(advisor.region),
                      ),
                      _Field(
                        label: l10n.teamWoreda,
                        value: advisor == null
                            ? l10n.teamWoredaValue
                            : _shown(advisor.woreda),
                      ),
                      _Field(label: l10n.teamStatus, value: statusValue),
                      _Field(
                        label: l10n.teamLastUpdate,
                        value: advisor == null
                            ? l10n.teamLastUpdateValue
                            : _shown(registryDateTime(advisor.updatedAt)),
                        last: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l10n.teamContactChannels,
                          style: AppText.listTitle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        _Contact(label: l10n.teamPhone, value: _shown(phone)),
                        const SizedBox(height: 8),
                        _Contact(label: l10n.teamEmail, value: _shown(email)),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.teamCall,
                                filled: false,
                                icon: Icons.phone_outlined,
                                onPressed: () => _open(phoneDialerUri(phone)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.teamEmailAction,
                                icon: Icons.mail_outline,
                                onPressed: () => _open(emailAppUri(email)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.teamAbout,
                          style: AppText.listTitle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.teamAboutBody,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.4,
                            color: AppTone.ink,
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

String _shown(String value) {
  return value.trim().isEmpty ? '—' : value.trim();
}

/// `tel:+251912345678` for the device dialer. Spaces in the registry phone are removed.
Uri? phoneDialerUri(String phone) {
  final String number = phone.replaceAll(RegExp(r'[^\d+]'), '');
  if (number.isEmpty) {
    return null;
  }
  return Uri.parse('tel:$number');
}

/// `mailto:name@example.com` so the device can offer Gmail or another mail app.
Uri? emailAppUri(String email) {
  final String address = email.trim();
  if (!address.contains('@')) {
    return null;
  }
  return Uri.parse('mailto:$address');
}

String _initials(String name) {
  final List<String> parts = name
      .split(RegExp(r'\s+'))
      .where((String part) {
        final String plain = part.replaceAll('.', '').toLowerCase();
        return plain.isNotEmpty && plain != 'dr';
      })
      .take(2)
      .toList();
  if (parts.isEmpty) {
    return '';
  }
  return parts.map((String part) => part[0].toUpperCase()).join();
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.buttonBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label.toUpperCase(),
                style: AppText.listSubtitle.copyWith(fontSize: 12),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppText.listTitle.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: AppText.listSubtitle.copyWith(fontSize: 13),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppText.listTitle.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
