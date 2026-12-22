import 'package:flutter/material.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../../../core/widgets/menu_row.dart';
import '../data/legal_documents.dart';
import 'legal_document_page.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return WeatherScaffold(
      title: l10n.about,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: <Widget>[
          const Center(child: _Mark()),
          const SizedBox(height: 16),
          Text(
            'OpenAgriNet',
            textAlign: TextAlign.center,
            style: AppText.welcome,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.aboutTagline,
            textAlign: TextAlign.center,
            style: AppText.listSubtitle,
          ),
          const SizedBox(height: 2),
          Text(
            l10n.appVersion(AppConfig.version),
            textAlign: TextAlign.center,
            style: AppText.listSubtitle,
          ),
          const SizedBox(height: 20),
          Text(
            l10n.aboutBody,
            style: AppText.listSubtitle.copyWith(
              color: AppTone.ink,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          MenuRow(
            icon: Icons.description_outlined,
            label: l10n.termsOfService,
            onTap: () =>
                _open(context, LegalDocumentKind.terms, l10n.termsOfService),
          ),
          const SizedBox(height: 10),
          MenuRow(
            icon: Icons.info_outline,
            label: l10n.licenses,
            onTap: () =>
                _open(context, LegalDocumentKind.licenses, l10n.licenses),
          ),
          const SizedBox(height: 10),
          MenuRow(
            icon: Icons.shield_outlined,
            label: l10n.privacyPolicy,
            onTap: () =>
                _open(context, LegalDocumentKind.privacy, l10n.privacyPolicy),
          ),
          const SizedBox(height: 10),
          MenuRow(
            icon: Icons.help_outline,
            label: l10n.helpAndSupport,
            onTap: () =>
                _open(context, LegalDocumentKind.help, l10n.helpAndSupport),
          ),
        ],
      ),
    );
  }
}

void _open(BuildContext context, LegalDocumentKind kind, String title) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LegalDocumentPage(kind: kind, title: title),
    ),
  );
}

class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greenBackground,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 80,
        child: Icon(Icons.spa, color: AppColors.toggleOnEnd, size: 34),
      ),
    );
  }
}
