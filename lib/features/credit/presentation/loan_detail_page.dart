import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../application/credit_consent.dart';
import '../data/consent_api.dart';
import '../data/credit_catalog.dart';
import 'consent_details_page.dart';

class LoanDetailPage extends ConsumerStatefulWidget {
  const LoanDetailPage({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<LoanDetailPage> createState() => _LoanDetailPageState();
}

class _LoanDetailPageState extends ConsumerState<LoanDetailPage> {
  late final TextEditingController _fayda;
  late final TextEditingController _otp;
  bool _otpSent = false;
  bool _busy = false;
  int _otpSeconds = 0;
  Timer? _otpTimer;
  ConsentFarmer? _farmer;
  String? _consentRequest;
  String? _maskedPhone;
  String? _faydaError;
  String? _otpError;

  @override
  void initState() {
    super.initState();
    _fayda = TextEditingController();
    _otp = TextEditingController();
    _fayda.addListener(_onFaydaEdited);
    _otp.addListener(_onOtpEdited);
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    _fayda.removeListener(_onFaydaEdited);
    _otp.removeListener(_onOtpEdited);
    _fayda.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _startOtpCountdown() {
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_otpSeconds <= 1) {
          _otpSeconds = 0;
          timer.cancel();
        } else {
          _otpSeconds -= 1;
        }
      });
    });
  }

  void _stopOtpCountdown() {
    _otpTimer?.cancel();
    _otpTimer = null;
    _otpSeconds = 0;
  }

  void _onFaydaEdited() {
    if (!mounted || (_farmer == null && _faydaError == null && !_otpSent)) {
      return;
    }
    if (_otp.text.isNotEmpty) {
      _otp.clear();
    }
    _stopOtpCountdown();
    setState(() {
      _farmer = null;
      _otpSent = false;
      _consentRequest = null;
      _maskedPhone = null;
      _faydaError = null;
      _otpError = null;
    });
  }

  void _onOtpEdited() {
    if (!mounted || _otpError == null) {
      return;
    }
    setState(() => _otpError = null);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LoanProduct product = loanById(widget.productId) ?? defaultLoan();
    final bool blocked =
        product.needsIncomeConsent && !ref.watch(incomeConsentProvider);
    final bool canSend = !blocked && !_busy && _farmer != null && !_otpSent;
    final bool canVerify =
        !blocked && !_busy && _otpSent && _consentRequest != null;
    final String category = switch (product.categoryId) {
      'input' => l10n.inputLoanCategory,
      'livestock' => l10n.livestockLoanCategory,
      _ => l10n.seedLoanCategory,
    };

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: BusyOverlay(
        busy: _busy,
        child: Scaffold(
          backgroundColor: pageBackground(context),
          body: Column(
            children: <Widget>[
              LightAppBar(title: product.name),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: <Widget>[
                    _Panel(
                      child: Column(
                        children: <Widget>[
                          DetailLine(
                            label: l10n.loanAmount,
                            value: '${product.amount} ETB',
                          ),
                          DetailLine(
                            label: l10n.loanInterest,
                            value: product.interest,
                          ),
                          DetailLine(
                            label: l10n.loanTenure,
                            value: product.tenure,
                          ),
                          DetailLine(
                            label: l10n.loanProvider,
                            value: l10n.loanBank,
                          ),
                          DetailLine(label: l10n.loanCategory, value: category),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _RequirementsCard(
                      title: l10n.requirements,
                      items: <String>[
                        l10n.requirementCropData,
                        l10n.landRegistryConsent,
                        l10n.consentShareFayda,
                        l10n.consentShareIncome,
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.shield_outlined,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.consentManagement,
                                  style: AppText.section,
                                ),
                              ),
                            ],
                          ),
                          const Divider(
                            height: 24,
                            color: AppColors.buttonBorder,
                          ),
                          Text(l10n.faydaId.toUpperCase(), style: AppText.meta),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: _faydaField(l10n)),
                              const SizedBox(width: 8),
                              _SearchButton(
                                label: l10n.searchAction,
                                onPressed: _busy ? null : _search,
                              ),
                            ],
                          ),
                          if (_faydaError != null) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              _faydaError!,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 12,
                                height: 1.2,
                              ),
                            ),
                          ],
                          if (_farmer != null) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              _matchedLabel(l10n),
                              style: AppText.listSubtitle.copyWith(
                                color: AppColors.primary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            _otpSent &&
                                    _maskedPhone != null &&
                                    _maskedPhone!.isNotEmpty
                                ? l10n.verifyOtpHintPhone(_maskedPhone!)
                                : l10n.verifyOtpHint,
                            style: AppText.listSubtitle.copyWith(
                              color: AppColors.primary,
                              fontSize: 13,
                            ),
                          ),
                          if (_otpSent) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              l10n.otpExpiresIn(_otpClock(_otpSeconds)),
                              style: AppText.listSubtitle.copyWith(
                                color: AppColors.primary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              key: const Key('otp-field'),
                              label: l10n.otpCode,
                              controller: _otp,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              errorText: _otpError,
                            ),
                          ],
                          const SizedBox(height: 16),
                          AppButton(
                            label: _otpSent ? l10n.verifyOtp : l10n.sendOtp,
                            onPressed: _otpSent
                                ? (canVerify ? _verify : null)
                                : (canSend ? _sendOtp : null),
                          ),
                        ],
                      ),
                    ),
                    if (blocked) ...<Widget>[
                      const SizedBox(height: 12),
                      NoticeBanner(
                        data: NoticeBannerData(
                          icon: Icons.info_outline,
                          label: l10n.incomeConsentBanner,
                          background: AppColors.warningFill,
                          foreground: AppColors.warningText,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    NoticeBanner(
                      data: NoticeBannerData(
                        icon: Icons.info_outline,
                        label: l10n.consentRequiredBanner,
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
      ),
    );
  }

  String _otpClock(int seconds) {
    final int minutes = seconds ~/ 60;
    final int rest = seconds % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  Widget _faydaField(AppLocalizations l10n) {
    return TextFormField(
      key: const Key('fayda-id-field'),
      controller: _fayda,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      style: const TextStyle(
        fontFamily: AppTheme.fontFamily,
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.3,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.statusFill,
        hintText: l10n.faydaIdHint,
        hintStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          color: AppColors.hint,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.3,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: _fieldBorder(BorderSide.none),
        enabledBorder: _fieldBorder(BorderSide.none),
        focusedBorder: _fieldBorder(const BorderSide(color: AppColors.primary)),
      ),
    );
  }

  String _matchedLabel(AppLocalizations l10n) {
    final ConsentFarmer farmer = _farmer!;
    if (farmer.phone.isEmpty) {
      return l10n.faydaMatchedName(farmer.name);
    }
    return l10n.faydaMatched(farmer.name, farmer.phone);
  }

  Future<void> _search() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String faydaId = _fayda.text.trim();
    if (faydaId.isEmpty) {
      setState(() {
        _farmer = null;
        _faydaError = l10n.faydaIdRequired;
      });
      return;
    }
    setState(() {
      _busy = true;
      _faydaError = null;
    });
    final ConsentApi api = ConsentApi(ref.read(apiClientProvider));
    await ref
        .read(accountStoreProvider)
        .keepSession(await api.refreshSession());
    final ApiResult result = await api.findFarmer(faydaId);
    if (!mounted) {
      return;
    }
    final ConsentFarmer? farmer = farmerFromConsent(result.json);
    _stopOtpCountdown();
    setState(() {
      _busy = false;
      _farmer = farmer;
      _otpSent = false;
      _consentRequest = null;
      _maskedPhone = null;
      _faydaError = farmer == null
          ? (result.message ??
                (result.ok ? l10n.faydaNotFound : l10n.consentRequestFailed))
          : null;
    });
  }

  Future<void> _sendOtp() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String faydaId = _fayda.text.trim();
    if (faydaId.isEmpty || _farmer == null) {
      setState(() => _faydaError = l10n.faydaIdRequired);
      return;
    }
    setState(() {
      _busy = true;
      _faydaError = null;
    });
    final ApiResult result = await ConsentApi(ref.read(apiClientProvider))
        .sendOtp(faydaId);
    if (!mounted) {
      return;
    }
    final ConsentOtpChallenge? challenge = otpChallengeFromConsent(result.json);
    if (challenge == null) {
      setState(() {
        _busy = false;
        _otpSent = false;
        _consentRequest = null;
        _faydaError = result.message ?? l10n.consentRequestFailed;
      });
      return;
    }
    setState(() {
      _busy = false;
      _consentRequest = challenge.consentRequest;
      _maskedPhone = challenge.maskedPhone;
      _otpSent = true;
      _otpSeconds = 60;
      _faydaError = null;
    });
    _startOtpCountdown();
  }

  Future<void> _verify() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String code = _otp.text.trim();
    final String? consentRequest = _consentRequest;
    if (code.length < 4 || consentRequest == null) {
      setState(() => _otpError = l10n.otpRequired);
      return;
    }
    setState(() {
      _busy = true;
      _otpError = null;
    });
    final ApiResult result = await ConsentApi(ref.read(apiClientProvider))
        .verifyOtp(consentRequest: consentRequest, otpCode: code);
    if (!mounted) {
      return;
    }
    if (!result.ok || !otpVerified(result.json)) {
      setState(() {
        _busy = false;
        _otpError = result.message ?? l10n.consentRequestFailed;
      });
      return;
    }
    setState(() => _busy = false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConsentDetailsPage(
          consentRequest: consentRequest,
          productId: widget.productId,
          applicantName: _farmer?.name ?? '',
          applicantPhone: _farmer?.phone ?? '',
          faydaId: _fayda.text.trim(),
          farmerImage: _farmer?.image ?? '',
        ),
      ),
    );
  }
}

OutlineInputBorder _fieldBorder(BorderSide side) {
  return OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(12)),
    borderSide: side,
  );
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTone.ink,
        backgroundColor: AppTone.card,
        side: const BorderSide(color: AppColors.buttonBorder),
        minimumSize: const Size(88, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        textStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      child: Text(label),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class _RequirementsCard extends StatelessWidget {
  const _RequirementsCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.shield_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(title, style: AppText.section),
              ],
            ),
            const SizedBox(height: 8),
            for (final String item in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.check, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: AppText.listTitle.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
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
