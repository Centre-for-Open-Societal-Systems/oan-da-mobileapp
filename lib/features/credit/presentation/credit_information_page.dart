import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/picker_field.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../application/application_history.dart';
import '../data/applications_api.dart';
import '../data/consent_api.dart';
import 'application_history_page.dart';
import 'credit_home_page.dart';
import 'loan_purpose_page.dart';

class CreditInformationPage extends ConsumerStatefulWidget {
  const CreditInformationPage({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<CreditInformationPage> createState() =>
      _CreditInformationPageState();
}

class _CreditInformationPageState extends ConsumerState<CreditInformationPage> {
  late final TextEditingController _amount;
  String _purpose = 'seeds';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: BusyOverlay(
        busy: _busy,
        child: Scaffold(
          backgroundColor: pageBackground(context),
          body: Column(
            children: <Widget>[
              LightAppBar(title: l10n.creditInformation),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTone.card,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                        border: Border.all(color: AppColors.buttonBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.account_balance_outlined,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.creditInformation,
                                    style: AppText.section,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              key: const Key('requested-amount'),
                              label: l10n.requestedAmount,
                              controller: _amount,
                              hint: l10n.requestedAmountValue,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                            ),
                            const SizedBox(height: 14),
                            PickerField(
                              label: l10n.loanPurpose,
                              hint: purposeLabel(l10n, _purpose),
                              value: purposeLabel(l10n, _purpose),
                              onTap: _pickPurpose,
                            ),
                            if (_error != null) ...<Widget>[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 12,
                                  height: 1.2,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            AppButton(
                              label: l10n.submitApplicationAction,
                              onPressed: _busy ? null : _submit,
                            ),
                          ],
                        ),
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

  Future<void> _pickPurpose() async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => LoanPurposePage(selectedId: _purpose),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _purpose = id);
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? amount = requestedAmount(_amount.text);
    if (amount == null) {
      setState(() => _error = l10n.applicationSubmitFailed);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final ApplicationsApi applications = ApplicationsApi(
      ref.read(apiClientProvider),
    );
    await ref
        .read(accountStoreProvider)
        .keepSession(
          await ConsentApi(ref.read(apiClientProvider)).refreshSession(),
        );
    final ApiResult created = await applications.create(
      loanProduct: widget.productId,
      requestedAmount: amount,
      loanReason: purposeLabel(l10n, _purpose),
    );
    final String? applicationId = applicationIdFromResponse(created.json);
    if (!mounted) {
      return;
    }
    if (!created.ok || applicationId == null) {
      setState(() {
        _busy = false;
        _error = created.message ?? l10n.applicationSubmitFailed;
      });
      return;
    }
    final ApiResult submitted = await applications.submit(applicationId);
    if (!mounted) {
      return;
    }
    if (!submitted.ok || !applicationSubmitted(submitted.json)) {
      setState(() {
        _busy = false;
        _error = submitted.message ?? l10n.applicationSubmitFailed;
      });
      return;
    }
    await ref.read(applicationHistoryProvider.notifier).refresh();
    if (!mounted) {
      return;
    }
    final NavigatorState navigator = Navigator.of(context);
    navigator.popUntil((Route<dynamic> route) {
      return route.settings.name == CreditHomePage.routeName || route.isFirst;
    });
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const ApplicationHistoryPage()),
    );
  }
}

int? requestedAmount(String raw) {
  final String digits = raw.replaceAll(RegExp(r'[^0-9.]'), '');
  if (digits.isEmpty) {
    return null;
  }
  final num? value = num.tryParse(digits);
  if (value == null || value <= 0) {
    return null;
  }
  return value.round();
}
