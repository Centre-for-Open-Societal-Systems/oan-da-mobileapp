import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';

class ConsentOrg {
  const ConsentOrg({
    required this.id,
    required this.icon,
    required this.total,
    required this.shareIds,
  });

  final String id;
  final IconData icon;
  final int total;
  final List<String> shareIds;
}

class ConsentHistoryItem {
  const ConsentHistoryItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}

class ConsentCategory {
  const ConsentCategory({required this.id, required this.icon});

  final String id;
  final IconData icon;
}

const List<ConsentOrg> consentOrgs = <ConsentOrg>[
  ConsentOrg(
    id: 'cbo',
    icon: Icons.account_balance_outlined,
    total: 3,
    shareIds: <String>['crop', 'land', 'income'],
  ),
  ConsentOrg(
    id: 'awash',
    icon: Icons.account_balance_outlined,
    total: 2,
    shareIds: <String>['fayda', 'transaction'],
  ),
  ConsentOrg(
    id: 'ata',
    icon: Icons.shopping_bag_outlined,
    total: 3,
    shareIds: <String>['buyer', 'commodity', 'contact'],
  ),
  ConsentOrg(
    id: 'ethio',
    icon: Icons.chat_bubble_outline,
    total: 2,
    shareIds: <String>['phone', 'alerts'],
  ),
  ConsentOrg(
    id: 'nmis',
    icon: Icons.description_outlined,
    total: 2,
    shareIds: <String>['prices', 'location'],
  ),
];

const List<ConsentCategory> consentCategories = <ConsentCategory>[
  ConsentCategory(id: 'credit', icon: Icons.account_balance_outlined),
  ConsentCategory(id: 'market', icon: Icons.shopping_bag_outlined),
  ConsentCategory(id: 'sms', icon: Icons.chat_bubble_outline),
];

ConsentOrg consentOrgById(String id) {
  return consentOrgs.firstWhere((ConsentOrg org) => org.id == id);
}

String consentOrgName(AppLocalizations l10n, String id) {
  return switch (id) {
    'cbo' => l10n.consentCboName,
    'awash' => l10n.consentAwashName,
    'ata' => l10n.consentAtaName,
    'ethio' => l10n.consentEthioName,
    _ => l10n.consentNmisName,
  };
}

String consentOrgDetailName(AppLocalizations l10n, String id) {
  return id == 'cbo' ? l10n.consentCboDetailName : consentOrgName(l10n, id);
}

String consentOrgSubtitle(AppLocalizations l10n, String id) {
  return switch (id) {
    'cbo' => l10n.consentCboSubtitle,
    'awash' => l10n.consentAwashSubtitle,
    'ata' => l10n.consentAtaSubtitle,
    'ethio' => l10n.consentEthioSubtitle,
    _ => l10n.consentNmisSubtitle,
  };
}

String consentOrgDetailSubtitle(AppLocalizations l10n, String id) {
  return id == 'cbo'
      ? l10n.consentCboDetailSubtitle
      : consentOrgSubtitle(l10n, id);
}

String consentOrgShortName(AppLocalizations l10n, String id) {
  return switch (id) {
    'cbo' => l10n.consentCboShort,
    'awash' => l10n.consentAwashName,
    'ata' => l10n.consentAtaShort,
    'ethio' => l10n.consentEthioShort,
    _ => l10n.consentNmisShort,
  };
}

String consentLastShared(AppLocalizations l10n, String id) {
  return switch (id) {
    'cbo' => l10n.consentCboLastShared,
    'awash' => l10n.consentAwashLastShared,
    'ata' => l10n.consentAtaLastShared,
    'ethio' => l10n.consentEthioLastShared,
    _ => l10n.consentNmisLastShared,
  };
}

String consentShareTitle(AppLocalizations l10n, String shareId) {
  return switch (shareId) {
    'crop' => l10n.consentShareCrop,
    'land' => l10n.consentShareLand,
    'income' => l10n.consentShareIncome,
    'fayda' => l10n.consentShareFayda,
    'transaction' => l10n.consentShareTransaction,
    'buyer' => l10n.consentShareBuyer,
    'commodity' => l10n.consentShareCommodity,
    'contact' => l10n.consentShareContact,
    'phone' => l10n.consentSharePhone,
    'alerts' => l10n.consentShareAlerts,
    'prices' => l10n.consentSharePrices,
    _ => l10n.consentShareLocation,
  };
}

String consentShareHint(AppLocalizations l10n, String shareId) {
  return shareId == 'transaction' ? l10n.optionalData : l10n.requiredForCredit;
}

String consentCategoryTitle(AppLocalizations l10n, String id) {
  return switch (id) {
    'credit' => l10n.consentCategoryCredit,
    'market' => l10n.consentCategoryMarket,
    _ => l10n.consentCategorySms,
  };
}

String consentCategorySubtitle(AppLocalizations l10n, String id) {
  return switch (id) {
    'credit' => l10n.consentCategoryCreditHint,
    'market' => l10n.consentCategoryMarketHint,
    _ => l10n.consentCategorySmsHint,
  };
}

List<ConsentHistoryItem> consentHistory(AppLocalizations l10n) {
  return <ConsentHistoryItem>[
    ConsentHistoryItem(
      icon: Icons.check,
      title: l10n.consentHistoryFarm,
      subtitle: l10n.consentHistoryFarmWhen,
    ),
    ConsentHistoryItem(
      icon: Icons.shield_outlined,
      title: l10n.consentHistoryRevoked,
      subtitle: l10n.consentHistoryRevokedWhen,
    ),
    ConsentHistoryItem(
      icon: Icons.check,
      title: l10n.consentHistoryAlerts,
      subtitle: l10n.consentHistoryAlertsWhen,
    ),
  ];
}
