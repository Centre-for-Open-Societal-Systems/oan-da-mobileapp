import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../profile/application/farmer_profile.dart';
import 'assistant_chat_page.dart';
import '../application/assistant_thread.dart';

void openAssistant(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const AssistantPage()));
}

/// Saved chats and the button that starts a new one.
class AssistantPage extends ConsumerWidget {
  const AssistantPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<AssistantThread> threads = ref.watch(assistantThreadsProvider);
    final String name = _firstName(
      ref.watch(farmerProfileProvider).maybeWhen(
        data: (FarmerProfile profile) => profile.resolved(l10n).name,
        orElse: () => l10n.farmerName,
      ),
    );
    final String hello = l10n.assistantHello(name);

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.aiAssistant,
            spoken: <String>[
              l10n.aiAssistant,
              hello,
              l10n.assistantHelpTitle,
              l10n.assistantSubtitle,
              l10n.recentChats,
              for (final AssistantThread thread in threads) thread.title,
              l10n.newChat,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              children: <Widget>[
                const Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.primary,
                  size: 36,
                ),
                const SizedBox(height: 16),
                Text(
                  hello,
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.assistantHelpTitle,
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.assistantSubtitle,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Text(l10n.recentChats, style: AppText.section),
                const SizedBox(height: 12),
                for (final AssistantThread thread in threads) ...<Widget>[
                  _ChatRow(
                    thread: thread,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AssistantChatPage(threadId: thread.id),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                AppButton(
                  label: l10n.newChat,
                  trailing: Icons.add,
                  onPressed: () => _start(context, ref, l10n),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _firstName(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return name;
    }
    return trimmed.split(RegExp(r'\s+')).first;
  }

  void _start(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final String id = ref
        .read(assistantThreadsProvider.notifier)
        .start(
          title: l10n.newChat,
          dateLabel: assistantDateLabel(
            Localizations.localeOf(context),
            DateTime.now(),
          ),
        );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AssistantChatPage(threadId: id)),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.thread, required this.onTap});

  final AssistantThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: thread.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: <Widget>[
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.greenBackground,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.chat_bubble_outline,
                        color: AppColors.toggleOnEnd,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          thread.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listTitle,
                        ),
                        if (thread.preview.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            thread.preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listSubtitle,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(thread.dateLabel, style: AppText.listSubtitle),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
