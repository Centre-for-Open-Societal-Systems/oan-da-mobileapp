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

String noticeKindLabel(AppLocalizations l10n, NoticeKind kind) {
  return switch (kind) {
    NoticeKind.weather => l10n.notifWeather,
    NoticeKind.credit => l10n.navCredit,
    NoticeKind.market => l10n.navMarket,
    NoticeKind.consents => l10n.dataConsents,
    NoticeKind.system => l10n.notifSystem,
  };
}
