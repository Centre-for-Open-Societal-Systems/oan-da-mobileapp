import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../da/data/da_services.dart';

/// One knowledge article, with the SMS snippet and dissemination.
class KnowledgeArticlePage extends StatelessWidget {
  const KnowledgeArticlePage({required this.article, super.key});

  final KnowledgeArticle article;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String published = article.publishedOn.isEmpty
        ? ''
        : knowledgeDateLabel(article.publishedOn);
    final List<String> paragraphs = article.body
        .split(RegExp(r'\n\s*\n'))
        .where((String part) => part.trim().isNotEmpty)
        .toList();
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.knowledgeBack,
            backgroundColor: AppTone.card,
            foregroundColor: AppTone.ink,
            showReadScreen: false,
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.buttonBorder),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          if (article.category.isNotEmpty)
                            _CategoryPill(label: article.category),
                          if (published.isNotEmpty) ...<Widget>[
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                l10n.knowledgePublished(published),
                                style: AppText.listSubtitle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(article.title, style: AppText.pageTitle),
                      if (article.summary.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(article.summary, style: _body),
                      ],
                      for (final String paragraph in paragraphs) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(paragraph, style: _body),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.knowledgeSmsTitle, style: AppText.section),
                      const SizedBox(height: 12),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.statusFill,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                          border: Border.all(color: AppColors.buttonBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(article.smsText, style: _body),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _smsMeta(l10n, article.smsText),
                        style: AppText.listSubtitle,
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: l10n.knowledgeSendFarmers,
                        leading: Icons.send_rounded,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  KnowledgeSendPage(article: article),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          l10n.knowledgeDispatchedNote,
                          textAlign: TextAlign.center,
                          style: AppText.listSubtitle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.knowledgeDissemination, style: AppText.section),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: l10n.knowledgeTotalSends,
                        value: '${article.sendCount}',
                      ),
                      _StatRow(
                        label: l10n.knowledgeLanguages,
                        value: _languageNames(l10n, article.languages),
                      ),
                      _StatRow(
                        label: l10n.knowledgeAudience,
                        value: l10n.knowledgeAllRegions,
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

/// SMS form filled from the article. Sending stays on this device.
class KnowledgeSendPage extends StatefulWidget {
  const KnowledgeSendPage({required this.article, super.key});

  final KnowledgeArticle article;

  @override
  State<KnowledgeSendPage> createState() => _KnowledgeSendPageState();
}

class _KnowledgeSendPageState extends State<KnowledgeSendPage> {
  late final TextEditingController _message = TextEditingController(
    text: widget.article.smsText,
  );
  bool _sms = true;
  bool _telegram = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String text = _message.text;
    final String segments = _segmentLabel(l10n, text);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.knowledgeSendTitle,
            backgroundColor: AppTone.card,
            foregroundColor: AppTone.ink,
            showReadScreen: false,
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.buttonBorder),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Text(widget.article.title, style: AppText.listSubtitle),
                const SizedBox(height: 16),
                Text(l10n.knowledgeMessage, style: AppText.section),
                const SizedBox(height: 8),
                TextField(
                  controller: _message,
                  minLines: 4,
                  maxLines: 8,
                  onChanged: (_) => setState(() {}),
                  style: AppFieldStyle.textStyle(
                    AppFieldStyle.hasText(_message.text),
                  ),
                  decoration: _fieldDecoration(
                    filled: AppFieldStyle.hasText(_message.text),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n.knowledgeCharacters(text.length)} · ${_smsSegmentLabel(l10n, text)}',
                  style: AppText.listSubtitle,
                ),
                const SizedBox(height: 16),
                Text(l10n.knowledgeLanguage, style: AppText.section),
                const SizedBox(height: 8),
                _ReadOnlyField(
                  value: _languageNames(l10n, widget.article.languages),
                ),
                const SizedBox(height: 16),
                Text(l10n.knowledgeChannels, style: AppText.section),
                Row(
                  children: <Widget>[
                    Checkbox(
                      value: _sms,
                      activeColor: AppColors.primary,
                      onChanged: (bool? value) =>
                          setState(() => _sms = value ?? false),
                    ),
                    Text(l10n.knowledgeSms, style: _body),
                    const SizedBox(width: 12),
                    Checkbox(
                      value: _telegram,
                      activeColor: AppColors.primary,
                      onChanged: (bool? value) =>
                          setState(() => _telegram = value ?? false),
                    ),
                    Text(l10n.knowledgeTelegram, style: _body),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: _Preview(message: text, caption: segments),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    l10n.knowledgeLivePreview,
                    style: AppText.listSubtitle,
                  ),
                ),
              ],
            ),
          ),
          ColoredBox(
            color: AppTone.card,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(l10n.planCancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: l10n.knowledgeSend,
                        onPressed: _sms || _telegram ? _confirm : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.knowledgeSendTitle),
          content: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.greenBackground,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: AppColors.primary),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.knowledgeDispatchedTitle,
                    style: AppText.section.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.knowledgeDispatchedBody,
                    style: _body.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).maybePop();
              },
              child: Text(l10n.doneAction),
            ),
          ],
        );
      },
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.message, required this.caption});

  final String message;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: const BorderRadius.all(Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: 240,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.all(Radius.circular(18)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  Text(
                    l10n.knowledgePreviewBrand,
                    style: AppText.listSubtitle.copyWith(
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.statusFill,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(message, style: _body),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      l10n.knowledgePreviewNow(caption),
                      style: AppText.listSubtitle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: AppColors.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: _body)),
          const SizedBox(width: 12),
          Text(value, style: _body.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final bool filled = AppFieldStyle.hasText(value);
    return DecoratedBox(
      decoration: AppFieldStyle.box(filled),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(value, style: AppFieldStyle.textStyle(filled)),
            ),
            Icon(Icons.keyboard_arrow_down, color: AppFieldStyle.caret),
          ],
        ),
      ),
    );
  }
}

TextStyle get _body => TextStyle(
  fontFamily: AppTheme.fontFamily,
  color: AppTone.ink,
  fontSize: 15,
  fontWeight: FontWeight.w400,
  height: 1.4,
);

InputDecoration _fieldDecoration({bool filled = false, String? hint}) {
  return AppFieldStyle.decoration(filled: filled, hintText: hint);
}

String _languageNames(AppLocalizations l10n, List<String> languages) {
  if (languages.isEmpty) {
    return l10n.english;
  }
  return languages
      .map((String code) {
        final String upper = code.toUpperCase();
        if (upper == 'EN') {
          return l10n.english;
        }
        if (upper == 'AM') {
          return l10n.amharic;
        }
        return code;
      })
      .join(', ');
}

String _smsMeta(AppLocalizations l10n, String text) {
  return '${l10n.knowledgeCharacters(text.length)} · ${_segmentLabel(l10n, text)}';
}

String _segmentLabel(AppLocalizations l10n, String text) {
  final int segments = knowledgeSegments(text);
  if (segments == 1) {
    return l10n.knowledgeSegment(1);
  }
  return l10n.knowledgeSegments(segments);
}

String _smsSegmentLabel(AppLocalizations l10n, String text) {
  final int segments = knowledgeSegments(text);
  if (segments == 1) {
    return l10n.knowledgeSmsSegment(1);
  }
  return l10n.knowledgeSmsSegments(segments);
}
