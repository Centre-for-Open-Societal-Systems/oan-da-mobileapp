import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/farmer_session.dart';
import '../../auth/data/password_api.dart';
import '../../weather/presentation/weather_scaffold.dart';

enum _PasswordStep { form, otp, done }

/// Signed-in password change. A code is sent first, then confirmed.
class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _created = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final TextEditingController _otp = TextEditingController();
  bool _hideCurrent = true;
  bool _hideCreated = true;
  bool _hideConfirm = true;
  _PasswordStep _step = _PasswordStep.form;
  String _destination = '';
  String _oldPassword = '';
  String _newPassword = '';
  String? _formError;
  bool _busy = false;
  int _resendLeft = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _current.dispose();
    _created.dispose();
    _confirm.dispose();
    _otp.dispose();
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

  Future<void> _sendCode() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String current = _current.text;
    final String created = _created.text;
    final String? problem = current.isEmpty
        ? l10n.passwordRequired
        : created.length < passwordMinLength
        ? l10n.passwordTooShort
        : created != _confirm.text
        ? l10n.passwordsDoNotMatch
        : created == current
        ? l10n.passwordMustDiffer
        : null;
    setState(() => _formError = problem);
    if (problem != null) {
      return;
    }
    await _requestCode(current, created);
  }

  Future<void> _requestCode(String current, String created) async {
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
    ).requestChange(oldPassword: current, newPassword: created);
    if (!mounted) {
      return;
    }
    if (!result.ok) {
      setState(() {
        _busy = false;
        _formError = result.message ?? l10n.passwordChangeFailed;
      });
      return;
    }
    setState(() {
      _busy = false;
      _oldPassword = current;
      _newPassword = created;
      _destination = passwordDestination(result.json);
      _otp.clear();
      _step = _PasswordStep.otp;
    });
    _startResend();
  }

  Future<void> _resend() async {
    if (_resendLeft > 0 || _busy) {
      return;
    }
    if (_oldPassword.isEmpty || _newPassword.isEmpty) {
      setState(() {
        _step = _PasswordStep.form;
        _formError = AppLocalizations.of(context).enterPasswordsAgain;
      });
      return;
    }
    await _requestCode(_oldPassword, _newPassword);
  }

  Future<void> _confirmCode() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!passwordOtpOk(_otp.text)) {
      setState(() => _formError = l10n.otpSixDigits);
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
    final ApiResult result = await PasswordApi(
      ref.read(apiClientProvider),
    ).verifyChange(_otp.text);
    if (!mounted) {
      return;
    }
    if (!result.ok) {
      setState(() {
        _busy = false;
        _formError = result.message ?? l10n.passwordChangeFailed;
      });
      return;
    }
    _resendTimer?.cancel();
    setState(() {
      _busy = false;
      _step = _PasswordStep.done;
    });
  }

  Future<void> _signInAgain() async {
    await clearSignedInUser(ref);
    await ref.read(farmerSessionProvider.notifier).signOut();
    if (!mounted) {
      return;
    }
    Navigator.of(context).popUntil((Route<void> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String subtitle = switch (_step) {
      _PasswordStep.form => l10n.changePasswordLead,
      _PasswordStep.otp => l10n.changePasswordOtpLead,
      _PasswordStep.done => l10n.passwordChangedSignOut,
    };
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: BusyOverlay(
        busy: _busy,
        child: WeatherScaffold(
          title: l10n.changePassword,
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: <Widget>[
              Text(
                subtitle,
                style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 18),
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
              if (_step == _PasswordStep.form) ..._form(l10n),
              if (_step == _PasswordStep.otp) ..._otpStep(l10n),
              if (_step == _PasswordStep.done) ..._done(l10n),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _form(AppLocalizations l10n) {
    return <Widget>[
      AppTextField(
        label: l10n.currentPassword,
        controller: _current,
        hint: l10n.enterPassword,
        icon: Icons.lock_outline,
        obscureText: _hideCurrent,
        textInputAction: TextInputAction.next,
        suffixIcon: _hideCurrent
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        onSuffix: () => setState(() => _hideCurrent = !_hideCurrent),
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: l10n.newPassword,
        controller: _created,
        hint: l10n.enterPassword,
        icon: Icons.lock_outline,
        obscureText: _hideCreated,
        textInputAction: TextInputAction.next,
        suffixIcon: _hideCreated
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        onSuffix: () => setState(() => _hideCreated = !_hideCreated),
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: l10n.confirmNewPassword,
        controller: _confirm,
        hint: l10n.reenterPassword,
        icon: Icons.lock_outline,
        obscureText: _hideConfirm,
        textInputAction: TextInputAction.done,
        suffixIcon: _hideConfirm
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        onSuffix: () => setState(() => _hideConfirm = !_hideConfirm),
      ),
      const SizedBox(height: 20),
      AppButton(
        label: l10n.sendCode,
        onPressed: _busy ? null : _sendCode,
      ),
    ];
  }

  List<Widget> _otpStep(AppLocalizations l10n) {
    final String destination = _destination.isEmpty
        ? l10n.farmerProfileDash
        : _destination;
    return <Widget>[
      Text(
        l10n.passwordCodeSent(destination),
        style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: l10n.oneTimeCode,
        controller: _otp,
        hint: l10n.sixDigitCode,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
      ),
      const SizedBox(height: 20),
      AppButton(
        label: l10n.changePassword,
        onPressed: _busy ? null : _confirmCode,
      ),
      const SizedBox(height: 14),
      Center(
        child: TextButton(
          onPressed: _busy || _resendLeft > 0 ? null : _resend,
          child: Text(
            _resendLeft > 0
                ? l10n.resendCodeIn(_resendLeft)
                : l10n.resendCodeAction,
          ),
        ),
      ),
    ];
  }

  List<Widget> _done(AppLocalizations l10n) {
    return <Widget>[
      Text(
        l10n.passwordChangedTitle,
        style: AppText.listTitle.copyWith(fontSize: 16),
      ),
      const SizedBox(height: 8),
      Text(
        l10n.passwordChangedSignOut,
        style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
      ),
      const SizedBox(height: 20),
      AppButton(label: l10n.signInAgain, onPressed: _signInAgain),
    ];
  }
}
