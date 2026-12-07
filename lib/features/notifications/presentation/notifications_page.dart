import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_pill.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../consents/presentation/consents_home_page.dart';
import '../../da/data/da_services.dart';
import '../../credit/presentation/credit_home_page.dart';
import '../../market/presentation/market_home_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../weather/presentation/weather_alerts_page.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../application/notification_inbox.dart';
import '../data/notification_catalog.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  int _filter = 0;
  final Set<String> _read = <String>{};
  List<FarmerNotice> _notices = const <FarmerNotice>[];
  final Map<String, String> _kindLabels = <String, String>{};
  bool _started = false;
  bool _ready = false;

  static const List<NoticeKind?> _filters = <NoticeKind?>[
    null,
    NoticeKind.weather,
    NoticeKind.credit,
    NoticeKind.market,
    NoticeKind.consents,
    NoticeKind.system,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    if (await _loadRegistry()) {
      return;
    }
    try {
      final List<FarmerNotice> notices = await ref
          .read(notificationInboxProvider)
          .load();
      if (!mounted) {
        return;
      }
      setState(() {
        _notices = notices;
        _ready = true;
        for (final FarmerNotice notice in notices) {
          if (notice.read) {
            _read.add(notice.id);
          }
        }
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _ready = true);
    }
  }

  /// Registry notifications for the signed-in agent. Every kind is kept.
  Future<bool> _loadRegistry() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return false;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return false;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .notifications(limit: 500);
      if (!mounted || !result.ok) {
        return false;
      }
      final List<RegistryNotice> notices = registryNoticesFromResponse(
        result.json,
      );
      setState(() {
        _kindLabels
          ..clear()
          ..addEntries(
            notices.map(
              (RegistryNotice notice) =>
                  MapEntry<String, String>(notice.id, notice.kind),
            ),
          );
        _notices = <FarmerNotice>[
          for (final RegistryNotice notice in notices)
            FarmerNotice(
              id: notice.id,
              kind: NoticeKind.system,
              title: notice.title,
              message: notice.body,
              read: notice.read,
              createdAt: notice.at,
            ),
        ];
        _ready = true;
        _read
          ..clear()
          ..addAll(
            notices
                .where((RegistryNotice notice) => notice.read)
                .map((RegistryNotice notice) => notice.id),
          );
      });
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(notificationInboxProvider);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FarmerNotice> notices = _notices;
    final NoticeKind? kind = _filters[_filter];
    final List<FarmerNotice> shown = <FarmerNotice>[
      for (final FarmerNotice notice in notices)
        if (kind == null || notice.kind == kind) notice,
    ];
    final List<FarmerNotice> actions = <FarmerNotice>[
      for (final FarmerNotice notice in shown)
        if (notice.action) notice,
    ];
    final List<FarmerNotice> updates = <FarmerNotice>[
      for (final FarmerNotice notice in shown)
        if (!notice.action) notice,
    ];

    return WeatherScaffold(
      title: l10n.notifications,
      spoken: actions.isEmpty ? null : actions.first.title,
      body: Column(
        children: <Widget>[
          const SizedBox(height: 12),
          ChipStrip(
            labels: <String>[
              l10n.notifFilterAll,
              l10n.notifWeather,
              l10n.navCredit,
              l10n.navMarket,
              l10n.dataConsents,
              l10n.notifSystem,
            ],
            selectedIndex: _filter,
            onSelected: (int index) => setState(() => _filter = index),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(
                    child: _ready
                        ? EmptyState(
                            icon: Icons.notifications_none,
                            title: l10n.notifEmptyTitle,
                            message: l10n.notifEmptyMessage,
                          )
                        : const CircularProgressIndicator(),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: <Widget>[
                      if (actions.isNotEmpty) ...<Widget>[
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: _ActionNeeded(),
                        ),
                        const SizedBox(height: 10),
                        for (final FarmerNotice notice in actions) ...<Widget>[
                          _NoticeCard(
                            notice: notice,
                            kindLabel: _label(l10n, notice),
                            unread: !_read.contains(notice.id),
                            onTap: () => _open(notice),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                      if (updates.isNotEmpty) ...<Widget>[
                        if (actions.isNotEmpty) const SizedBox(height: 8),
                        Text(l10n.newUpdates, style: AppText.section),
                        const SizedBox(height: 10),
                        for (final FarmerNotice notice in updates) ...<Widget>[
                          _NoticeCard(
                            notice: notice,
                            kindLabel: _label(l10n, notice),
                            unread: !_read.contains(notice.id),
                            onTap: () => _open(notice),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _label(AppLocalizations l10n, FarmerNotice notice) {
    final String kind = _kindLabels[notice.id] ?? '';
    if (kind.isNotEmpty) {
      return kind;
    }
    return noticeKindLabel(l10n, notice.kind);
  }

  void _open(FarmerNotice notice) {
    setState(() => _read.add(notice.id));
    if (_kindLabels.containsKey(notice.id)) {
      showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text(notice.title),
            content: Text(notice.message),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(AppLocalizations.of(context).close),
              ),
            ],
          );
        },
      );
      return;
    }
    unawaited(ref.read(notificationInboxProvider).markRead(notice.id));
    final Widget page = switch (notice.kind) {
      NoticeKind.weather => const WeatherAlertsPage(),
      NoticeKind.credit => const CreditHomePage(),
      NoticeKind.market => const MarketHomePage(),
      NoticeKind.consents => const ConsentsHomePage(),
      NoticeKind.system => const SettingsPage(),
    };
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: notice.kind == NoticeKind.credit
            ? const RouteSettings(name: CreditHomePage.routeName)
            : null,
        builder: (_) => page,
      ),
    );
  }
}

IconData _noticeIcon(NoticeKind kind) {
  return switch (kind) {
    NoticeKind.weather => Icons.wb_sunny_outlined,
    NoticeKind.credit => Icons.account_balance_outlined,
    NoticeKind.market => Icons.storefront_outlined,
    NoticeKind.consents => Icons.verified_user_outlined,
    NoticeKind.system => Icons.notifications_none,
  };
}

String _noticeWhen(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return raw;
  }
  final DateTime local = parsed.toLocal();
  final String day = local.day.toString().padLeft(2, '0');
  final String month = local.month.toString().padLeft(2, '0');
  final String hour = local.hour.toString().padLeft(2, '0');
  final String minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} $hour:$minute';
}

class _ActionNeeded extends StatelessWidget {
  const _ActionNeeded();

  @override
  Widget build(BuildContext context) {
    final String label = AppLocalizations.of(context).actionNeeded;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(100)),
        border: Border.all(color: AppColors.priceDown),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.info_outline,
              size: 16,
              color: AppColors.priceDown,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                color: AppColors.priceDown,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.kindLabel,
    required this.unread,
    required this.onTap,
  });

  final FarmerNotice notice;
  final String kindLabel;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color mark = notice.action
        ? AppColors.priceDown
        : AppColors.buttonFill;
    return Semantics(
      button: true,
      label: notice.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: notice.action
                  ? AppColors.priceDown
                  : AppColors.buttonBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.greenBackground,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Icon(
                      _noticeIcon(notice.kind),
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          StatusPill(
                            label: kindLabel,
                            background: AppColors.creditFill,
                            foreground: AppColors.primary,
                          ),
                          const Spacer(),
                          if (unread)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: mark,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox.square(dimension: 8),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notice.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notice.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.listSubtitle.copyWith(height: 1.35),
                      ),
                      if (notice.createdAt.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          _noticeWhen(notice.createdAt),
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ],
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
