import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../application/assistant_thread.dart';

/// One conversation. Questions stay on the phone, with a local reply.
class AssistantChatPage extends ConsumerStatefulWidget {
  const AssistantChatPage({super.key, required this.threadId});

  final String threadId;

  @override
  ConsumerState<AssistantChatPage> createState() => _AssistantChatPageState();
}

class _AssistantChatPageState extends ConsumerState<AssistantChatPage> {
  final TextEditingController _question = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _question.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _question.removeListener(_rebuild);
    _focus.dispose();
    _question.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AssistantThread? thread = _thread(
      ref.watch(assistantThreadsProvider),
    );
    final String title = thread?.title ?? l10n.aiAssistant;
    final bool composing = _focus.hasFocus || _question.text.isNotEmpty;
    final String spoken = <String>[
      title,
      for (final AssistantMessage message
          in thread?.messages ?? const <AssistantMessage>[])
        message.text,
    ].join('. ');

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            ScreenAppBar(
              title: title,
              spoken: spoken,
              backgroundColor: pageBackground(context),
              foregroundColor: AppTone.ink,
              readScreenColor: AppColors.primary,
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: <Widget>[
                  for (final AssistantMessage message
                      in thread?.messages ??
                          const <AssistantMessage>[]) ...<Widget>[
                    _MessageBubble(message: message),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: _question,
                    focusNode: _focus,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(l10n),
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      height: 1.3,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.statusFill,
                      hintText: l10n.askQuestionHint,
                      hintStyle: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: AppColors.hint,
                        fontSize: 16,
                        height: 1.3,
                      ),
                      prefixIcon: Icon(
                        composing
                            ? Icons.photo_camera_outlined
                            : Icons.chat_bubble_outline,
                        color: AppColors.body,
                        size: 20,
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 48,
                      ),
                      suffixIcon: composing
                          ? const Icon(
                              Icons.mic_none_outlined,
                              color: AppColors.body,
                              size: 20,
                            )
                          : null,
                      suffixIconConstraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 48,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: _fieldBorder,
                      enabledBorder: _fieldBorder,
                      focusedBorder: _fieldBorder,
                      disabledBorder: _fieldBorder,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: l10n.send,
                    trailing: Icons.arrow_forward,
                    onPressed: () => _send(l10n),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  AssistantThread? _thread(List<AssistantThread> threads) {
    for (final AssistantThread thread in threads) {
      if (thread.id == widget.threadId) {
        return thread;
      }
    }
    return null;
  }

  void _send(AppLocalizations l10n) {
    final String question = _question.text.trim();
    if (question.isEmpty) {
      return;
    }
    ref
        .read(assistantThreadsProvider.notifier)
        .send(
          threadId: widget.threadId,
          question: question,
          reply: l10n.assistantOfflineReply,
          untitled: l10n.newChat,
        );
    _question.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) {
        return;
      }
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

}

const OutlineInputBorder _fieldBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  borderSide: BorderSide.none,
);

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    if (!message.fromUser) {
      return Text(
        message.text,
        style: AppText.listSubtitle.copyWith(
          color: AppTone.ink,
          fontSize: 15,
          height: 1.45,
        ),
      );
    }
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.86,
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.greenBackground,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              message.text,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                color: AppColors.textPrimary,
                fontSize: 15,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
