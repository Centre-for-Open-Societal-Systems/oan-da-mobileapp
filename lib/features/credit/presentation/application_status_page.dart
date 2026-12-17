import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/status_pill.dart';
import '../../auth/application/auth_providers.dart';
import '../data/applications_api.dart';
import '../data/credit_catalog.dart';

class ApplicationStatusPage extends ConsumerStatefulWidget {
  const ApplicationStatusPage({super.key, this.application});

  final CreditApplication? application;

  @override
  ConsumerState<ApplicationStatusPage> createState() =>
      _ApplicationStatusPageState();
}

class _ApplicationStatusPageState extends ConsumerState<ApplicationStatusPage> {
  CreditApplication? _item;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _item = widget.application;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final String id = widget.application?.id ?? '';
    if (id.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _loading = true);
    CreditApplication? detail;
    try {
      detail = applicationFromDetail(
        (await ApplicationsApi(ref.read(apiClientProvider)).detail(id)).json,
      );
    } on Object {
      detail = null;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      if (detail != null) {
        _item = detail;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CreditApplication? item = _item;
    final LoanProduct seed = defaultLoan();
    final String id = item?.id ?? 'APP-2026-042';
    final String status = item?.status ?? 'underReview';
    final String headline = item == null
        ? '${seed.name} · ${l10n.applicationAmount} ETB'
        : _headline(item);
    final String note = item == null
        ? '${l10n.applicationNote} · ${l10n.purposeFertilizer}'
        : item.purpose;
    final _Badge badge = _badge(l10n, status, item?.statusLabel ?? '');
    final int reached = _reached(status, item?.currentStep ?? 0);
    return BusyOverlay(
      busy: _loading,
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            LightAppBar(title: l10n.applicationStatus),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(child: Text(id, style: AppText.section)),
                      StatusPill(
                        label: badge.label,
                        background: badge.background,
                        foreground: badge.foreground,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(headline, style: AppText.listTitle),
                  if (note.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(note, style: AppText.listSubtitle),
                  ],
                  if (item != null && _hasDetails(item)) ...<Widget>[
                    const SizedBox(height: 8),
                    if (item.loanType.isNotEmpty)
                      DetailLine(
                        label: l10n.loanTypeLabel,
                        value: item.loanType,
                      ),
                    if (item.loanProduct.isNotEmpty)
                      DetailLine(
                        label: l10n.loanProductLabel,
                        value: item.loanProduct,
                      ),
                    if (item.bank.isNotEmpty)
                      DetailLine(label: l10n.loanProvider, value: item.bank),
                    if (item.created.isNotEmpty)
                      DetailLine(
                        label: l10n.applicationCreated,
                        value: _created(item.created),
                      ),
                  ],
                  const SizedBox(height: 20),
                  Text(l10n.progress, style: AppText.section),
                  const SizedBox(height: 8),
                  _step(
                    done: reached >= 1,
                    label: l10n.progressSubmitted,
                    subtitle: item != null && item.created.isNotEmpty
                        ? _created(item.created)
                        : l10n.progressSubmittedDetail,
                    icon: Icons.check,
                  ),
                  const SizedBox(height: 10),
                  _step(
                    done: reached >= 2,
                    label: l10n.underReview,
                    subtitle: reached >= 2
                        ? l10n.progressReviewDetail
                        : l10n.progressPending,
                    icon: Icons.check,
                  ),
                  const SizedBox(height: 10),
                  _step(
                    done: reached >= 3,
                    label: l10n.progressAssessment,
                    subtitle: l10n.progressPending,
                    icon: Icons.description_outlined,
                  ),
                  const SizedBox(height: 10),
                  _step(
                    done: reached >= 4,
                    label: l10n.progressApproval,
                    subtitle: l10n.progressPending,
                    icon: Icons.description_outlined,
                  ),
                  const SizedBox(height: 10),
                  _step(
                    done: reached >= 5,
                    label: l10n.progressDisbursement,
                    subtitle: l10n.progressPending,
                    icon: Icons.account_balance_outlined,
                  ),
                  const SizedBox(height: 16),
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.info_outline,
                      label: l10n.disbursementNote,
                      background: AppColors.warningFill,
                      foreground: AppColors.warningText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _headline(CreditApplication item) {
  if (item.productName.isEmpty) {
    return item.title;
  }
  if (item.amount.isEmpty) {
    return item.productName;
  }
  return '${item.productName} · ${item.amount} ETB';
}

bool _hasDetails(CreditApplication item) {
  return item.loanType.isNotEmpty ||
      item.loanProduct.isNotEmpty ||
      item.bank.isNotEmpty ||
      item.created.isNotEmpty;
}

int _reached(String status, int step) {
  final int fromStatus = switch (status) {
    'repaid' => 5,
    'approved' => 4,
    'underReview' => 2,
    _ => 1,
  };
  if (step < 1) {
    return fromStatus;
  }
  final int capped = step > 5 ? 5 : step;
  return capped > fromStatus ? capped : fromStatus;
}

_Badge _badge(AppLocalizations l10n, String status, String statusLabel) {
  final String label = switch (status) {
    'approved' => l10n.statusApproved,
    'repaid' => l10n.statusRepaid,
    'underReview' => l10n.underReview,
    _ => statusLabel.isEmpty ? l10n.underReview : statusLabel,
  };
  final bool solid = status == 'underReview' || status == 'open';
  return _Badge(
    label: label,
    background: solid ? AppColors.buttonFill : AppColors.greenBackground,
    foreground: solid ? AppColors.onFilled : AppColors.toggleOnEnd,
  );
}

String _created(String raw) {
  final String trimmed = raw.split('.').first.replaceFirst('T', ' ');
  return trimmed;
}

Widget _step({
  required bool done,
  required String label,
  required String subtitle,
  required IconData icon,
}) {
  return MenuRow(
    icon: done ? Icons.check : icon,
    label: label,
    subtitle: subtitle,
    showChevron: false,
  );
}

class _Badge {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;
}
