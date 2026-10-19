import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/option_row.dart';
import '../../../core/widgets/section_header.dart';
import '../application/consent_grants.dart';

class GrantAccessPage extends ConsumerStatefulWidget {
  const GrantAccessPage({super.key});

  @override
  ConsumerState<GrantAccessPage> createState() => _GrantAccessPageState();
}

class _GrantAccessPageState extends ConsumerState<GrantAccessPage> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _codeFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _code.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool complete = _code.text.length == 6;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grantAccessTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                MenuRow(
                  icon: Icons.account_balance_outlined,
                  label: l10n.consentAwashName,
                  subtitle: l10n.consentAwashSubtitle,
                  showChevron: false,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.grantRequest(l10n.consentAwashName),
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                SectionHeader(title: l10n.requestedData),
                const SizedBox(height: 4),
                OptionRow(
                  title: l10n.consentShareFayda,
                  subtitle: l10n.requiredForCredit,
                  bordered: true,
                  trailing: const Icon(
                    Icons.check,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 8),
                OptionRow(
                  title: l10n.consentShareTransaction,
                  subtitle: l10n.optionalData,
                  bordered: true,
                  trailing: const Icon(
                    Icons.check,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const Divider(height: 32, color: AppColors.buttonBorder),
                Text(
                  l10n.confirmWithOtp,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.otpSent,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                _OtpEntry(
                  controller: _code,
                  focusNode: _codeFocus,
                  label: l10n.otpSent,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: l10n.grantAccess,
                  onPressed: complete
                      ? () {
                          ref
                              .read(consentGrantsProvider.notifier)
                              .grantAwashTransaction();
                          Navigator.of(context).pop();
                        }
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.resendCode,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpEntry extends StatelessWidget {
  const _OtpEntry({
    required this.controller,
    required this.focusNode,
    required this.label,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;

  static const int length = 6;

  @override
  Widget build(BuildContext context) {
    final String code = controller.text;
    final int active = code.length >= length ? length - 1 : code.length;
    return Semantics(
      label: label,
      textField: true,
      child: SizedBox(
        height: 48,
        child: Stack(
          children: <Widget>[
            Row(
              children: <Widget>[
                for (int index = 0; index < length; index++) ...<Widget>[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTone.card,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10),
                        ),
                        border: Border.all(
                          color: index == active
                              ? AppColors.primary
                              : AppColors.buttonBorder,
                          width: index == active ? 1.5 : 1,
                        ),
                      ),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Text(
                            index < code.length ? code[index] : '',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.oneTimeCode],
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(length),
              ],
              style: const TextStyle(color: Color(0x00000000), fontSize: 20),
              cursorColor: const Color(0x00000000),
              showCursor: false,
              enableInteractiveSelection: false,
              decoration: const InputDecoration(
                counterText: '',
                filled: true,
                fillColor: Color(0x00000000),
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
