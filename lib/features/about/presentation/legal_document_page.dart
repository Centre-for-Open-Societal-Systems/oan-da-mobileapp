import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../data/legal_documents.dart';

/// Scrollable sample document opened from About.
class LegalDocumentPage extends StatefulWidget {
  const LegalDocumentPage({super.key, required this.kind, required this.title});

  final LegalDocumentKind kind;
  final String title;

  @override
  State<LegalDocumentPage> createState() => _LegalDocumentPageState();
}

class _LegalDocumentPageState extends State<LegalDocumentPage> {
  String? _body;
  bool _loading = true;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final bool amharic = Localizations.localeOf(context).languageCode == 'am';
    try {
      final String text = await rootBundle.loadString(
        legalDocumentAsset(widget.kind, amharic: amharic),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _body = text.trim();
        _loading = false;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _body = '';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String body = _body ?? '';
    return WeatherScaffold(
      title: widget.title,
      body: _loading
          ? const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: ListShimmer(key: Key('legal-document-shimmer'), rows: 6),
            )
          : body.isEmpty
          ? Center(
              child: EmptyState(
                icon: Icons.description_outlined,
                title: l10n.listEmptyTitle,
                message: l10n.listEmptyMessage,
              ),
            )
          : ListView(
              key: const Key('legal-document-body'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Text(
                  body,
                  style: AppText.listSubtitle.copyWith(
                    color: AppTone.ink,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
            ),
    );
  }
}
