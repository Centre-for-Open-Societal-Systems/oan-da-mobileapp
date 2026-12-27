import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_theme.dart';
import '../application/auth_providers.dart';
import '../data/password_api.dart';

/// Portal-access request shown from "Contact your administrator."
///
/// The form is the signed-in look of the DA portal. Sending the request is
/// not wired yet.
class RequestPortalAccessDialog extends StatefulWidget {
  const RequestPortalAccessDialog({super.key});

  @override
  State<RequestPortalAccessDialog> createState() =>
      _RequestPortalAccessDialogState();
}

class _RequestPortalAccessDialogState extends State<RequestPortalAccessDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _office = TextEditingController();
  final TextEditingController _message = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _officeError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _office.dispose();
    _message.dispose();
    super.dispose();
  }

  void _send() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String email = _email.text.trim();
    final bool emailOk = email.contains('@') && email.contains('.');
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.nameRequired : null;
      _emailError = emailOk ? null : l10n.emailRequired;
      _officeError = _office.text.trim().isEmpty
          ? l10n.woredaOfficeRequired
          : null;
    });
    // The registry call is still pending. A complete form stays on this screen.
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _AccessCard(
      title: l10n.requestPortalAccess,
      subtitle: l10n.requestPortalAccessSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _AccessField(
            label: l10n.fullName,
            required: true,
            controller: _name,
            hint: l10n.portalFullNameHint,
            textInputAction: TextInputAction.next,
            errorText: _nameError,
          ),
          const SizedBox(height: 16),
          _AccessField(
            label: l10n.emailAddress,
            required: true,
            controller: _email,
            hint: l10n.portalEmailHint,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            errorText: _emailError,
          ),
          const SizedBox(height: 16),
          _AccessField(
            label: l10n.woredaOffice,
            required: true,
            controller: _office,
            hint: l10n.woredaOfficeHint,
            textInputAction: TextInputAction.next,
            errorText: _officeError,
          ),
          const SizedBox(height: 16),
          _AccessField(
            label: l10n.requestMessage,
            controller: _message,
            maxLines: 4,
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.requestMessageHelp,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontFamilyFallback: AppTheme.fontFamilyFallback,
              color: AppTone.muted,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 8,
            children: <Widget>[
              _CancelButton(onPressed: () => Navigator.of(context).pop()),
              _GreenButton(label: l10n.sendRequest, onPressed: _send),
            ],
          ),
        ],
      ),
    );
  }
}

enum _ForgotStep { request, verify, done }

/// Forgot-password screen shown from the sign-in form.
class ForgotPasswordDialog extends ConsumerStatefulWidget {
  const ForgotPasswordDialog({super.key});

  @override
  ConsumerState<ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<ForgotPasswordDialog> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _otp = TextEditingController();
  final TextEditingController _created = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  String? _usernameError;
  String? _formError;
  _ForgotStep _step = _ForgotStep.request;
  String _account = '';
  bool _busy = false;
  bool _hideCreated = true;
  bool _hideConfirm = true;
  int _resendLeft = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _username.dispose();
    _otp.dispose();
    _created.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _startResend() {
    _resendTimer?.cancel();
    setState(() => _resendLeft = passwordResendSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendLeft <= 1) {
        timer.cancel();
        setState(() => _resendLeft = 0);
        return;
      }
      setState(() => _resendLeft -= 1);
    });
  }

  Future<void> _send() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String username = _username.text.trim();
    setState(() {
      _usernameError = username.isEmpty ? l10n.usernameRequired : null;
      _formError = null;
    });
    if (username.isEmpty) {
      return;
    }
    await _request(username);
  }

  Future<void> _request(String username) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!await ref.read(connectivityPortProvider).isOnline) {
      setState(() => _formError = l10n.tryAgainMoment);
      return;
    }
    setState(() {
      _busy = true;
      _formError = null;
    });
    final ApiResult result = await PasswordApi(
      ref.read(apiClientProvider),
    ).requestForgot(username);
    if (!mounted) {
      return;
    }
    if (!result.ok && !passwordForgotHidden(result)) {
      setState(() {
        _busy = false;
        _formError = result.message ?? l10n.tryAgainMoment;
      });
      return;
    }
    setState(() {
      _busy = false;
      _account = username;
      _step = _ForgotStep.verify;
      _otp.clear();
    });
    _startResend();
  }

  Future<void> _reset() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? problem = !passwordOtpOk(_otp.text)
        ? l10n.otpSixDigits
        : _created.text.length < passwordMinLength
        ? l10n.passwordResetMin
        : _created.text != _confirm.text
        ? l10n.passwordsDoNotMatch
        : null;
    setState(() => _formError = problem);
    if (problem != null) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      setState(() => _formError = l10n.tryAgainMoment);
      return;
    }
    setState(() {
      _busy = true;
      _formError = null;
    });
    final ApiResult result = await PasswordApi(ref.read(apiClientProvider))
        .verifyForgot(
          username: _account,
          otp: _otp.text,
          newPassword: _created.text,
        );
    if (!mounted) {
      return;
    }
    if (!result.ok || !passwordSucceeded(result.json)) {
      final String code = passwordErrorCode(result.json);
      setState(() {
        _busy = false;
        _formError = code == 'INVALID_OTP' || code == 'OTP_EXPIRED'
            ? l10n.invalidOtp
            : result.message ?? l10n.invalidOtp;
      });
      return;
    }
    _resendTimer?.cancel();
    setState(() {
      _busy = false;
      _step = _ForgotStep.done;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String subtitle = switch (_step) {
      _ForgotStep.request => l10n.forgotPasswordSubtitle,
      _ForgotStep.verify => l10n.forgotPasswordOtpLead,
      _ForgotStep.done => l10n.passwordChangedDone,
    };
    return _AccessCard(
      title: l10n.forgotPassword,
      subtitle: subtitle,
      footer: Column(
        children: <Widget>[
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                l10n.rememberPasswordLead,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  color: AppTone.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Text(
                  l10n.backToSignIn,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontFamilyFallback: AppTheme.fontFamilyFallback,
                    color: AppColors.visitGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            l10n.ministryFooter,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontFamilyFallback: AppTheme.fontFamilyFallback,
              color: AppTone.muted,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_formError != null) ...<Widget>[
            Text(
              _formError!,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontFamilyFallback: AppTheme.fontFamilyFallback,
                color: AppColors.error,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_step == _ForgotStep.request) ...<Widget>[
            _AccessField(
              label: l10n.username,
              required: true,
              controller: _username,
              hint: l10n.usernameHint,
              textInputAction: TextInputAction.done,
              errorText: _usernameError,
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: _GreenButton(
                label: l10n.sendCode,
                onPressed: _busy ? () {} : () => _send(),
                expand: true,
              ),
            ),
          ],
          if (_step == _ForgotStep.verify) ...<Widget>[
            Text(
              l10n.forgotCodeSent(_account),
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontFamilyFallback: AppTheme.fontFamilyFallback,
                color: AppTone.muted,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            _AccessField(
              label: l10n.oneTimeCode,
              required: true,
              controller: _otp,
              hint: l10n.sixDigitCode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            _AccessField(
              label: l10n.newPassword,
              required: true,
              controller: _created,
              obscureText: _hideCreated,
              textInputAction: TextInputAction.next,
              onSuffix: () => setState(() => _hideCreated = !_hideCreated),
              suffixIcon: _hideCreated
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            const SizedBox(height: 16),
            _AccessField(
              label: l10n.confirmNewPassword,
              required: true,
              controller: _confirm,
              obscureText: _hideConfirm,
              textInputAction: TextInputAction.done,
              onSuffix: () => setState(() => _hideConfirm = !_hideConfirm),
              suffixIcon: _hideConfirm
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: _GreenButton(
                label: l10n.resetPassword,
                onPressed: _busy ? () {} : () => _reset(),
                expand: true,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: _busy || _resendLeft > 0
                    ? null
                    : () => _request(_account),
                child: Text(
                  _resendLeft > 0
                      ? l10n.resendCodeIn(_resendLeft)
                      : l10n.resendCodeAction,
                ),
              ),
            ),
          ],
          if (_step == _ForgotStep.done) ...<Widget>[
            Text(
              l10n.passwordUpdated,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontFamilyFallback: AppTheme.fontFamilyFallback,
                color: AppTone.ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.signInWithNewPassword,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontFamilyFallback: AppTheme.fontFamilyFallback,
                color: AppTone.muted,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: _GreenButton(
                label: l10n.backToSignIn,
                onPressed: () => Navigator.of(context).pop(),
                expand: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccessCard extends StatelessWidget {
  const _AccessCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double maxHeight = MediaQuery.sizeOf(context).height - 48;
    return Dialog(
      backgroundColor: AppTone.card,
      surfaceTintColor: AppTone.card,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 440, maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontFamilyFallback: AppTheme.fontFamilyFallback,
                            color: AppTone.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontFamilyFallback: AppTheme.fontFamilyFallback,
                            color: AppTone.muted,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CloseButton(label: l10n.close),
                ],
              ),
              const SizedBox(height: 16),
              Divider(height: 1, thickness: 1, color: AppColors.buttonBorder),
              const SizedBox(height: 18),
              child,
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppTone.isDark ? AppColors.darkPage : AppColors.statusFill,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).pop(),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(Icons.close, size: 18, color: AppTone.ink),
          ),
        ),
      ),
    );
  }
}

class _AccessField extends StatelessWidget {
  const _AccessField({
    required this.label,
    required this.controller,
    this.required = false,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.errorText,
    this.maxLines = 1,
    this.obscureText = false,
    this.suffixIcon,
    this.onSuffix,
  });

  final String label;
  final TextEditingController controller;
  final bool required;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? errorText;
  final int maxLines;
  final bool obscureText;
  final IconData? suffixIcon;
  final VoidCallback? onSuffix;

  @override
  Widget build(BuildContext context) {
    final bool dark = AppTone.isDark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontFamilyFallback: AppTheme.fontFamilyFallback,
              color: AppTone.ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
            children: <InlineSpan>[
              if (required)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: AppColors.priceDown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? _) {
            final bool filled = AppFieldStyle.hasText(controller.text);
            return TextField(
              controller: controller,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              maxLines: maxLines,
              obscureText: obscureText,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontFamilyFallback: AppTheme.fontFamilyFallback,
                color: AppTone.ink,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: dark
                    ? AppColors.darkPage
                    : AppFieldStyle.fill(filled),
                hintText: hint,
                hintStyle: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  color: AppColors.fieldPlaceholder,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  height: 1.3,
                ),
                errorText: errorText,
                errorStyle: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                  height: 1.2,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: maxLines > 1 ? 14 : 14,
                ),
                border: _border(const BorderSide(color: Color(0xFFE2E8F0))),
                enabledBorder: _border(
                  const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: _border(
                  const BorderSide(color: AppColors.visitGreen, width: 1.4),
                ),
                errorBorder: _border(const BorderSide(color: AppColors.error)),
                focusedErrorBorder: _border(
                  const BorderSide(color: AppColors.error),
                ),
                suffixIcon: suffixIcon == null
                    ? null
                    : IconButton(
                        onPressed: onSuffix,
                        icon: Icon(suffixIcon, color: AppTone.muted),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }

  OutlineInputBorder _border(BorderSide side) {
    return OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      borderSide: side,
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTone.ink,
        backgroundColor: AppTone.card,
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        elevation: 0,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        textStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontFamilyFallback: AppTheme.fontFamilyFallback,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
      child: Text(l10n.cancel),
    );
  }
}

class _GreenButton extends StatelessWidget {
  const _GreenButton({
    required this.label,
    required this.onPressed,
    this.expand = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll<double>(0),
        backgroundColor: const WidgetStatePropertyAll<Color>(
          AppColors.visitGreen,
        ),
        foregroundColor: const WidgetStatePropertyAll<Color>(
          AppColors.onFilled,
        ),
        overlayColor: const WidgetStatePropertyAll<Color>(Color(0x00000000)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        minimumSize: WidgetStatePropertyAll<Size>(
          expand ? const Size.fromHeight(52) : const Size(0, 44),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
        ),
        textStyle: const WidgetStatePropertyAll<TextStyle>(
          TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontFamilyFallback: AppTheme.fontFamilyFallback,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ),
      child: Text(label),
    );
  }
}
