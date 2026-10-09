import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../prompts/app_prompts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/brand_header.dart';
import '../widgets/menu_row.dart';
import 'faq_topic_page.dart';

class FaqPage extends ConsumerWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BrandHeader(
            mark: l10n.brandMark,
            title: l10n.brandTitle,
            notificationsLabel: l10n.notifications,
            profileLabel: l10n.profile,
            onBack: () => Navigator.of(context).maybePop(),
            onNotifications: () => AppPrompts.notifications(context, ref),
            onProfile: () {},
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Text(l10n.navFaq, style: AppText.pageTitle),
                const SizedBox(height: 4),
                Text(l10n.faqSubtitle, style: AppText.listSubtitle),
                const SizedBox(height: 16),
                MenuRow(
                  icon: Icons.help_outline,
                  label: l10n.cropFaq,
                  subtitle: l10n.cropFaqSubtitle,
                  onTap: () => _openTopic(context, 'crop'),
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.help_outline,
                  label: l10n.livestockFaq,
                  subtitle: l10n.livestockFaqSubtitle,
                  onTap: () => _openTopic(context, 'livestock'),
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.bug_report_outlined,
                  label: l10n.pestId,
                  subtitle: l10n.pestFaqSubtitle,
                  onTap: () => AppPrompts.camera(context),
                ),
                const SizedBox(height: 10),
                MenuRow(
                  icon: Icons.shopping_bag_outlined,
                  label: l10n.marketplaces,
                  subtitle: l10n.marketplacesSubtitle,
                  onTap: () => _openTopic(context, 'market'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openTopic(BuildContext context, String topicId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FaqTopicPage(topicId: topicId)),
    );
  }
}
