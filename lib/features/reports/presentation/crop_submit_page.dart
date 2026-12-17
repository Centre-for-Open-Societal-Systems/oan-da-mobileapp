import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';

/// Review shown after the last crop step, then the harvesting submit result.
class CropSubmitPage extends ConsumerStatefulWidget {
  const CropSubmitPage({
    super.key,
    required this.farmerName,
    required this.farmerId,
    required this.crop,
    required this.year,
    required this.season,
    required this.body,
  });

  final String farmerName;
  final String farmerId;
  final String crop;
  final String year;
  final String season;
  final Map<String, Object?> body;

  @override
  ConsumerState<CropSubmitPage> createState() => _CropSubmitPageState();
}

class _CropSubmitPageState extends ConsumerState<CropSubmitPage> {
  bool _busy = false;
  bool _done = false;

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return;
    }
    if (!online || account == null || account.token.isEmpty) {
      return;
    }
    setState(() => _busy = true);
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .saveFarmerCrops(widget.farmerId, widget.body);
    if (!mounted) {
      return;
    }
    if (!result.ok) {
      setState(() => _busy = false);
      final String message = result.message ?? '';
      if (message.isNotEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
      return;
    }
    setState(() {
      _busy = false;
      _done = true;
    });
  }

  void _finish() {
    final NavigatorState navigator = Navigator.of(context);
    navigator.pop();
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: _done
          ? SafeArea(child: _success(l10n))
          : Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.cropSubmitStart,
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textPrimary,
                  showReadScreen: false,
                ),
                const Divider(height: 1, color: AppColors.buttonBorder),
                Expanded(child: _review(l10n)),
              ],
            ),
    );
  }

  Widget _review(AppLocalizations l10n) {
    final DateTime now = DateTime.now();
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final String date = '${now.day} ${months[now.month - 1]} ${now.year}';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.creditFill,
              child: Text(
                _initials(widget.farmerName),
                style: AppText.listTitle.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.cropSubmitTitle(widget.farmerName),
                    style: AppText.pageTitle.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.cropSubmitIntro,
                    style: AppText.listSubtitle.copyWith(color: AppColors.body),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          l10n.cropRequestSummary,
          style: AppText.meta.copyWith(
            color: AppColors.body,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Column(
            children: <Widget>[
              _row(
                l10n.cropSubmitFarmer,
                '${widget.farmerName} — ${widget.farmerId}',
              ),
              _row(l10n.cropSubmitCrop, widget.crop),
              _row(
                l10n.cropSubmitYearSeason,
                '${widget.year} · ${widget.season}',
              ),
              _row(l10n.cropSubmitRegistry, l10n.cropSubmitRegistryValue),
              _row(l10n.cropSubmitEntered, l10n.cropSubmitEnteredValue),
              _row(l10n.cropSubmitDate, date),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            const Icon(
              Icons.notifications_none,
              size: 18,
              color: AppColors.body,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.cropSubmitNotice,
                style: AppText.listSubtitle.copyWith(color: AppColors.body),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton.secondary(
                label: l10n.cancel,
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: l10n.cropSubmitAction,
                onPressed: _busy ? null : _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _success(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        children: <Widget>[
          const Spacer(),
          const CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.creditFill,
            child: Icon(Icons.check, color: AppColors.primary, size: 36),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.cropSubmitSuccess,
            textAlign: TextAlign.center,
            style: AppText.pageTitle.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.cropSubmitSuccessBody(
              widget.farmerName,
              widget.farmerId,
              widget.crop,
              widget.year,
              widget.season,
            ),
            textAlign: TextAlign.center,
            style: AppText.listSubtitle.copyWith(color: AppColors.body),
          ),
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              border: Border.all(color: const Color(0xFFC2410C)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                l10n.cropSubmitPending,
                style: AppText.meta.copyWith(
                  color: const Color(0xFFC2410C),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const Spacer(),
          AppButton(label: l10n.cropSubmitDone, onPressed: _finish),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(color: AppColors.body),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.listSubtitle.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _initials(String name) {
  final List<String> parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return '';
  }
  if (parts.length == 1) {
    return parts.first.substring(0, 1).toUpperCase();
  }
  return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
      .toUpperCase();
}
