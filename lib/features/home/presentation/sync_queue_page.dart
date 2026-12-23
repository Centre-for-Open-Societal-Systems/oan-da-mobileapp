import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/providers.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/sync_state.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../../core/widgets/search_clear_button.dart';

/// Offline captures waiting on this device. Opened from Sync queue.
class SyncQueuePage extends ConsumerStatefulWidget {
  const SyncQueuePage({super.key});

  @override
  ConsumerState<SyncQueuePage> createState() => _SyncQueuePageState();
}

class _SyncQueuePageState extends ConsumerState<SyncQueuePage> {
  final TextEditingController _search = TextEditingController();
  List<OutboxEntry> _rows = const <OutboxEntry>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final List<OutboxEntry> rows = await ref
          .read(appDatabaseProvider)
          .allOutbox();
      if (!mounted) {
        return;
      }
      setState(() {
        _rows = rows;
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<_QueueItem> items = <_QueueItem>[
      for (final OutboxEntry row in _rows)
        if (query.isEmpty ||
            row.entityType.toLowerCase().contains(query) ||
            row.entityId.toLowerCase().contains(query))
          _fromOutbox(l10n, row),
    ];
    final int awaiting = _rows
        .where(
          (OutboxEntry row) =>
              row.syncState == RecordSyncState.savedOnDevice.name ||
              row.syncState == RecordSyncState.awaitingSync.name ||
              row.syncState == RecordSyncState.syncing.name,
        )
        .length;
    final int conflicts = _rows
        .where(
          (OutboxEntry row) =>
              row.syncState == RecordSyncState.conflictNeedsReview.name,
        )
        .length;
    final int failed = _rows
        .where(
          (OutboxEntry row) =>
              row.syncState == RecordSyncState.needsCorrection.name,
        )
        .length;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.syncQueue, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('sync-queue-list'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatCard(
                        label: l10n.syncAwaiting,
                        value: '$awaiting',
                        color: _awaiting,
                        icon: const Icon(
                          Icons.access_time_outlined,
                          color: _awaiting,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        label: l10n.syncConflictsLabel,
                        value: '$conflicts',
                        color: _conflict,
                        icon: SvgPicture.asset(
                          AppImages.alert,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatCard(
                        label: l10n.syncFailedLabel,
                        value: '$failed',
                        color: _failed,
                        icon: SvgPicture.asset(
                          AppImages.alertRed,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        label: l10n.syncDeviceStorage,
                        value: '${_rows.length}',
                        color: _storage,
                        icon: SvgPicture.asset(
                          AppImages.tabletSmartphone,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            SvgPicture.asset(
                              AppImages.deviceSyncQueue,
                              width: 32,
                              height: 32,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.syncDeviceQueue,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.syncDeviceQueueHint,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _SearchField(
                                controller: _search,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _SyncButton(label: l10n.syncAction),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_loading)
                          const ListShimmer(
                            key: Key('sync-queue-shimmer'),
                            rows: 4,
                          )
                        else if (items.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 20, 8, 24),
                            child: EmptyState(
                              icon: Icons.cloud_done_outlined,
                              title: l10n.syncEmptyTitle,
                              message: l10n.syncEmptyMessage,
                            ),
                          )
                        else
                          for (final _QueueItem item in items)
                            _QueueRow(item: item),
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

const Color _awaiting = Color(0xFFD07818);
const Color _conflict = Color(0xFF8B4DC4);
const Color _failed = Color(0xFFC82828);
const Color _storage = AppColors.visitGreen;

_QueueItem _fromOutbox(AppLocalizations l10n, OutboxEntry row) {
  final String state = row.syncState;
  if (state == RecordSyncState.conflictNeedsReview.name) {
    return _QueueItem(
      title: row.entityType,
      detail: row.entityId,
      status: l10n.syncConflict,
      color: const Color(0xFF983ED4),
      fill: const Color(0xFFFBF6FF),
    );
  }
  if (state == RecordSyncState.needsCorrection.name) {
    return _QueueItem(
      title: row.entityType,
      detail: row.entityId,
      status: l10n.syncFailedLabel,
      color: const Color(0xFFDC2626),
      fill: const Color(0xFFFEF2F2),
    );
  }
  return _QueueItem(
    title: row.entityType,
    detail: row.entityId,
    status: l10n.syncAwaiting,
    color: const Color(0xFFD97706),
    fill: const Color(0xFFFFFBEB),
  );
}

class _QueueItem {
  const _QueueItem({
    required this.title,
    required this.detail,
    required this.status,
    required this.color,
    required this.fill,
  });

  final String title;
  final String detail;
  final String status;
  final Color color;
  final Color fill;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(color: color, child: const SizedBox(width: 4)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              label,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ),
                          icon,
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        value,
                        style: AppText.listTitle.copyWith(fontSize: 26),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final bool filled = AppFieldStyle.hasText(controller.text);
        return TextField(
          key: const Key('sync-queue-search'),
          controller: controller,
          onChanged: onChanged,
          style: AppFieldStyle.textStyle(filled, fontSize: 14),
          decoration: AppFieldStyle.decoration(
            filled: filled,
            hintText: l10n.syncSearchHint,
            prefixIcon: SvgPicture.asset(
              AppImages.searchGrey,
              width: 20,
              height: 20,
              fit: BoxFit.scaleDown,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 44,
            ),
            suffixIcon: SearchClearButton(
              controller: controller,
              onCleared: () => onChanged(''),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        );
      },
    );
  }
}

class _SyncButton extends StatelessWidget {
  const _SyncButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () {},
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: _storage,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SvgPicture.asset(AppImages.refreshWhite, width: 18, height: 18),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    color: AppColors.onFilled,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.item});

  final _QueueItem item;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.buttonBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.detail,
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: item.fill,
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                border: Border.all(color: item.color),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  item.status,
                  style: AppText.listTitle.copyWith(
                    fontSize: 12,
                    color: item.color,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
