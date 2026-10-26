import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../application/grievance_list.dart';
import '../data/grievance_api.dart';
import '../data/grievance_catalog.dart';

class TrackGrievancePage extends ConsumerStatefulWidget {
  const TrackGrievancePage({super.key});

  @override
  ConsumerState<TrackGrievancePage> createState() => _TrackGrievancePageState();
}

class _TrackGrievancePageState extends ConsumerState<TrackGrievancePage> {
  final TextEditingController _reference = TextEditingController();
  GrievanceRecord? _found;
  bool _busy = false;
  bool _missing = false;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BusyOverlay(
      busy: _busy,
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            LightAppBar(title: l10n.trackGrievanceTitle, showReadScreen: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
                children: <Widget>[
                  const Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.greenBackground,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 72,
                        child: Icon(
                          Icons.search,
                          color: AppColors.primary,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.trackByReference,
                    textAlign: TextAlign.center,
                    style: AppText.section,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _reference,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _track(),
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.trackIdHint,
                      hintStyle: AppText.listSubtitle.copyWith(fontSize: 16),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.body,
                        size: 22,
                      ),
                      filled: true,
                      fillColor: AppColors.statusFill,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: _border,
                      enabledBorder: _border,
                      focusedBorder: _border,
                      disabledBorder: _border,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(label: l10n.trackAction, onPressed: _track),
                  if (_found != null) ...<Widget>[
                    const SizedBox(height: 8),
                    DetailLine(
                      label: l10n.trackStatus,
                      value: grievanceStatusLabel(l10n, _found!.statusId),
                    ),
                    DetailLine(
                      label: l10n.trackLastUpdate,
                      value: grievanceDate(l10n, _found!.updated),
                    ),
                  ] else if (_missing) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(
                      l10n.trackNotFound,
                      textAlign: TextAlign.center,
                      style: AppText.listSubtitle,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _track() async {
    final String query = _reference.text.trim();
    if (query.isEmpty) {
      setState(() {
        _found = null;
        _missing = false;
      });
      return;
    }
    if (await ref.read(connectivityPortProvider).isOnline) {
      if (!mounted) {
        return;
      }
      setState(() => _busy = true);
      final GrievanceRecord? remote = await _search(query);
      if (!mounted) {
        return;
      }
      final GrievanceRecord? found = remote ?? _local(query);
      setState(() {
        _busy = false;
        _found = found;
        _missing = found == null;
      });
      return;
    }
    final GrievanceRecord? found = _local(query);
    setState(() {
      _found = found;
      _missing = found == null;
    });
  }

  GrievanceRecord? _local(String query) {
    final String needle = query.toLowerCase();
    for (final GrievanceRecord item in ref.read(grievanceListProvider)) {
      if (item.reference.toLowerCase() == needle) {
        return item;
      }
    }
    return null;
  }

  Future<GrievanceRecord?> _search(String query) async {
    final GrievanceApi api = GrievanceApi(ref.read(apiClientProvider));
    try {
      await ref.read(accountStoreProvider).keepSession(await api.refresh());
    } on Object {
      // The search still runs with the current session.
    }
    try {
      final result = await api.search(query);
      final GrievancePage? page = grievancesFromResponse(result.json);
      if (!result.ok || page == null || page.items.isEmpty) {
        return null;
      }
      final String needle = query.toLowerCase();
      for (final GrievanceRecord item in page.items) {
        if (item.reference.toLowerCase() == needle) {
          return item;
        }
      }
      return page.items.first;
    } on Object {
      return null;
    }
  }
}

const OutlineInputBorder _border = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  borderSide: BorderSide.none,
);
