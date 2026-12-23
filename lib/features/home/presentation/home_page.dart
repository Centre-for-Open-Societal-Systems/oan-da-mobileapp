import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/farm_note_view.dart';
import '../../../core/database/sync_state.dart';
import '../../../core/sync/offline_sync.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_button.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

enum _FormError { requiredNote, tooLong }

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _noteController = TextEditingController();
  _FormError? _formError;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final SaveResult result = await ref
        .read(offlineSyncProvider)
        .saveFarmNote(_noteController.text);
    if (!mounted) {
      return;
    }
    setState(() {
      switch (result) {
        case SaveResult.saved:
          _formError = null;
          _noteController.clear();
        case SaveResult.empty:
          _formError = _FormError.requiredNote;
        case SaveResult.tooLong:
          _formError = _FormError.tooLong;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = ref.watch(appLocaleProvider);
    final AsyncValue<List<FarmNoteView>> records = ref.watch(
      farmRecordsProvider,
    );

    return Scaffold(
      backgroundColor: pageBackground(context),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop() ? const AppBackButton() : null,
        title: Text(l10n.homeTitle),
        actions: <Widget>[
          AccessibleTapTarget(
            semanticLabel: l10n.english,
            tooltip: l10n.language,
            selected: locale.languageCode == 'en',
            onTap: () => ref
                .read(appLocaleProvider.notifier)
                .setLocale(const Locale('en')),
            child: Text(
              l10n.englishShort,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          AccessibleTapTarget(
            semanticLabel: l10n.amharic,
            tooltip: l10n.language,
            selected: locale.languageCode == 'am',
            onTap: () => ref
                .read(appLocaleProvider.notifier)
                .setLocale(const Locale('am')),
            child: Text(
              l10n.amharicShort,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: AppColors.buttonBorder,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ColoredBox(
            color: AppColors.statusFill,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                l10n.offlineStatus,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: records.when(
              loading: () => const SizedBox.shrink(),
              error: (Object _, StackTrace _) => Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.storageError),
              ),
              data: (List<FarmNoteView> rows) {
                if (rows.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.emptyRecords),
                  );
                }
                return ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (BuildContext context, int index) {
                    return _RecordRow(record: rows[index]);
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ListenableBuilder(
                  listenable: _noteController,
                  builder: (BuildContext context, Widget? _) {
                    final bool filled = AppFieldStyle.hasText(
                      _noteController.text,
                    );
                    return TextField(
                      controller: _noteController,
                      textInputAction: TextInputAction.done,
                      style: AppFieldStyle.textStyle(filled),
                      decoration: AppFieldStyle.decoration(
                        filled: filled,
                        hintText: l10n.noteHint,
                        errorText: switch (_formError) {
                          null => null,
                          _FormError.requiredNote => l10n.noteRequired,
                          _FormError.tooLong => l10n.noteTooLong,
                        },
                      ),
                      onSubmitted: (_) => _save(),
                    );
                  },
                ),
                const SizedBox(height: 12),
                AppButton(label: l10n.save, onPressed: _save),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordRow extends ConsumerWidget {
  const _RecordRow({required this.record});

  final FarmNoteView record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RecordSyncState state = RecordSyncState.values.firstWhere(
      (RecordSyncState value) => value.name == record.syncState,
      orElse: () => RecordSyncState.savedOnDevice,
    );
    final String stateLabel = switch (state) {
      RecordSyncState.savedOnDevice => l10n.savedOnDevice,
      RecordSyncState.awaitingSync => l10n.awaitingSync,
      RecordSyncState.syncing => l10n.syncingState,
      RecordSyncState.syncedValidated => l10n.syncedValidated,
      RecordSyncState.needsCorrection => l10n.needsCorrection,
      RecordSyncState.conflictNeedsReview => l10n.conflictNeedsReview,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(record.note)),
                AccessibleTapTarget(
                  semanticLabel: l10n.delete,
                  tooltip: l10n.delete,
                  onTap: () =>
                      ref.read(offlineSyncProvider).deleteFarmNote(record.id),
                  child: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            Text(stateLabel, style: TextStyle(color: AppTone.muted)),
            if (state == RecordSyncState.conflictNeedsReview) ...<Widget>[
              if (record.serverNote != null)
                Text(record.serverNote!, style: TextStyle(color: AppTone.ink)),
              const SizedBox(height: AppButton.gap),
              AppButton(
                label: l10n.keepMine,
                onPressed: () => ref
                    .read(offlineSyncProvider)
                    .resolveConflict(record.id, ConflictChoice.keepMine),
              ),
              const SizedBox(height: AppButton.gap),
              AppButton.secondary(
                label: l10n.keepServer,
                onPressed: () => ref
                    .read(offlineSyncProvider)
                    .resolveConflict(record.id, ConflictChoice.keepServer),
              ),
              const SizedBox(height: AppButton.gap),
              AppButton.secondary(
                label: l10n.merge,
                onPressed: () => ref
                    .read(offlineSyncProvider)
                    .resolveConflict(record.id, ConflictChoice.merge),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
