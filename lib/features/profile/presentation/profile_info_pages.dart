import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../application/remote_profile.dart';
import '../data/profile_api.dart';

class PersonalInfoPage extends ConsumerWidget {
  const PersonalInfoPage({super.key, this.profile});

  final RemoteProfile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<ProfileSnapshot> remote = ref.watch(remoteProfileProvider);
    final RemoteProfile? shown = remote.value?.profile ?? profile;
    return _InfoPage(
      title: l10n.personalInfo,
      heading: l10n.personalInformation,
      loading: remote.isLoading && shown == null,
      message: shown == null ? remote.value?.message : null,
      emptyLabel: l10n.notProvided,
      rows: <(String, String)>[
        (l10n.fullName, shown?.fullName ?? ''),
        (l10n.gender, shown?.gender ?? ''),
        (l10n.phoneNumber, shown?.phone ?? ''),
        (l10n.language, languageLabel(l10n, shown?.language ?? '')),
      ],
    );
  }
}

class AccountInfoPage extends ConsumerWidget {
  const AccountInfoPage({super.key, this.profile});

  final RemoteProfile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<ProfileSnapshot> remote = ref.watch(remoteProfileProvider);
    final RemoteProfile? shown = remote.value?.profile ?? profile;
    final String email = _email(shown);
    return _InfoPage(
      title: l10n.accountInfo,
      heading: l10n.accountInformation,
      loading: remote.isLoading && shown == null,
      message: shown == null ? remote.value?.message : null,
      emptyLabel: l10n.notProvided,
      rows: <(String, String)>[
        (l10n.userRole, shown?.role ?? ''),
        (l10n.organization, shown?.organization ?? ''),
        (l10n.employeeEmail, email),
        (l10n.memberSince, shown?.memberSince ?? ''),
      ],
    );
  }
}

String _email(RemoteProfile? profile) {
  if (profile == null) {
    return '';
  }
  if (profile.email.isNotEmpty) {
    return profile.email;
  }
  return profile.employeeEmail;
}

String languageLabel(AppLocalizations l10n, String code) {
  switch (code.trim().toLowerCase()) {
    case 'en':
    case 'english':
      return l10n.english;
    case 'am':
    case 'amharic':
      return l10n.amharic;
    default:
      return code.trim();
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({
    required this.title,
    required this.heading,
    required this.rows,
    required this.loading,
    required this.emptyLabel,
    this.message,
  });

  final String title;
  final String heading;
  final List<(String, String)> rows;
  final bool loading;
  final String emptyLabel;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return BusyOverlay(
      busy: loading,
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            ScreenAppBar(title: title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTone.card,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.person_outline,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(heading, style: AppText.section),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(
                            height: 1,
                            color: AppColors.buttonBorder,
                          ),
                          const SizedBox(height: 16),
                          for (final (String label, String value)
                              in rows) ...<Widget>[
                            _ReadOnlyField(
                              label: label,
                              value: value.trim().isEmpty ? emptyLabel : value,
                              muted: value.trim().isEmpty,
                            ),
                            const SizedBox(height: 14),
                          ],
                          if (message != null && message!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                message!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 12,
                                  height: 1.2,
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
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({
    required this.label,
    required this.value,
    required this.muted,
  });

  final String label;
  final String value;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.statusFill,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  color: muted ? AppColors.hint : AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
