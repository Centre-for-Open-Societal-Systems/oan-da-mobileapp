import '../../../core/l10n/app_localizations.dart';

enum NoticeKind { weather, credit, market, consents, system }

class FarmerNotice {
  const FarmerNotice({
    required this.id,
    required this.kind,
    required this.title,
    required this.message,
    this.action = false,
    this.read = false,
    this.createdAt = '',
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String message;
  final bool action;
  final bool read;
  final String createdAt;

  FarmerNotice copyWith({bool? read}) {
    return FarmerNotice(
      id: id,
      kind: kind,
      title: title,
      message: message,
      action: action,
      read: read ?? this.read,
      createdAt: createdAt,
    );
  }
}

List<FarmerNotice> farmerNotices(AppLocalizations l10n) {
  return <FarmerNotice>[
    FarmerNotice(
      id: 'heavy-rain',
      kind: NoticeKind.weather,
      title: l10n.notifHeavyRain,
      message: l10n.notifHeavyRainBody,
      action: true,
    ),
    FarmerNotice(
      id: 'teff-price',
      kind: NoticeKind.market,
      title: l10n.notifTeffPrice,
      message: l10n.notifTeffPriceBody,
    ),
    FarmerNotice(
      id: 'data-updated',
      kind: NoticeKind.system,
      title: l10n.notifDataUpdated,
      message: l10n.notifDataUpdatedBody,
    ),
    FarmerNotice(
      id: 'credit-rain',
      kind: NoticeKind.credit,
      title: l10n.notifHeavyRain,
      message: l10n.notifHeavyRainBody,
    ),
    FarmerNotice(
      id: 'consent-review',
      kind: NoticeKind.consents,
      title: l10n.notifConsentTitle,
      message: l10n.notifConsentBody,
    ),
  ];
}

String noticeKindLabel(AppLocalizations l10n, NoticeKind kind) {
  return switch (kind) {
    NoticeKind.weather => l10n.notifWeather,
    NoticeKind.credit => l10n.navCredit,
    NoticeKind.market => l10n.navMarket,
    NoticeKind.consents => l10n.dataConsents,
    NoticeKind.system => l10n.notifSystem,
  };
}
