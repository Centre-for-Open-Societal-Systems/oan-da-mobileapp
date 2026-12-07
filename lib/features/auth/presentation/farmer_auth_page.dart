import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../profile/application/farmer_profile.dart';
import '../application/auth_providers.dart';
import '../application/auth_repository.dart';
import '../application/farmer_session.dart';
import 'auth_frame.dart';

/// Sign in and create account, swapped in place so the home route stays put.
class FarmerAuthPage extends ConsumerStatefulWidget {
  const FarmerAuthPage({super.key});

  @override
  ConsumerState<FarmerAuthPage> createState() => _FarmerAuthPageState();
}

class _FarmerAuthPageState extends ConsumerState<FarmerAuthPage> {
  bool _creating = false;

  @override
  Widget build(BuildContext context) {
    if (_creating) {
      return CreateAccountView(
        onSignIn: () => setState(() => _creating = false),
      );
    }
    return SignInView(onRegister: () => setState(() => _creating = true));
  }
}

class SignInView extends ConsumerStatefulWidget {
  const SignInView({super.key, required this.onRegister});

  final VoidCallback onRegister;

  @override
  ConsumerState<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends ConsumerState<SignInView> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _remember = false;
  bool _obscure = true;
  bool _resetNote = false;
  bool _busy = false;
  String? _emailError;
  String? _passwordError;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _loadEmail();
  }

  Future<void> _loadEmail() async {
    final String? saved = await ref
        .read(farmerSessionProvider.notifier)
        .rememberedEmail();
    if (!mounted || saved == null || saved.isEmpty) {
      return;
    }
    setState(() {
      _email.text = saved;
      _remember = true;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _emailOk {
    final String value = _email.text.trim();
    return value.contains('@') && value.contains('.');
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() {
      _emailError = _emailOk ? null : l10n.emailRequired;
      _passwordError = _password.text.isEmpty ? l10n.passwordRequired : null;
      _formError = null;
    });
    if (!_emailOk || _password.text.isEmpty) {
      return;
    }
    setState(() => _busy = true);
    final AuthAttempt attempt = await ref
        .read(authGatewayProvider)
        .agentLogin(email: _email.text, password: _password.text);
    if (!mounted) {
      return;
    }
    if (!attempt.entered) {
      setState(() {
        _busy = false;
        _formError = authAttemptMessage(l10n, attempt);
      });
      return;
    }
    await ref
        .read(farmerSessionProvider.notifier)
        .signIn(rememberEmail: _remember, email: _email.text);
    final String name = attempt.account?.fullName ?? '';
    if (name.isNotEmpty) {
      final FarmerProfile current =
          ref.read(farmerProfileProvider).value ?? FarmerProfile.defaults;
      await ref
          .read(farmerProfileProvider.notifier)
          .save(current.copyWith(name: name));
    }
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AuthFrame(
      title: l10n.farmerSignIn,
      subtitle: l10n.signInSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            label: l10n.email,
            controller: _email,
            icon: Icons.mail_outline,
            hint: l10n.emailHint,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            errorText: _emailError,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.password,
            controller: _password,
            icon: Icons.lock_outline,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            errorText: _passwordError,
            suffixIcon: _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffix: () => setState(() => _obscure = !_obscure),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: AccessibleTapTarget(
                  semanticLabel: l10n.rememberMe,
                  onTap: () => setState(() => _remember = !_remember),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        _remember
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: _remember ? AppColors.primary : AppColors.body,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.rememberMe,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listTitle.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AccessibleTapTarget(
                semanticLabel: l10n.forgotPassword,
                onTap: () {
                  setState(() {
                    _resetNote = _emailOk;
                    _emailError = _emailOk ? null : l10n.emailRequired;
                  });
                },
                child: Text(
                  l10n.forgotPassword,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppTone.link,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          if (_resetNote) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.forgotPasswordMessage,
              style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.4),
            ),
          ],
          if (_formError != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_formError!, style: _formErrorStyle),
          ],
          const SizedBox(height: 16),
          AppButton(
            label: l10n.continueToSignIn,
            trailing: Icons.arrow_forward,
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: 16),
          AuthLinkLine(
            lead: l10n.newToOan,
            action: l10n.registerAccount,
            onTap: widget.onRegister,
          ),
        ],
      ),
    );
  }
}

class CreateAccountView extends ConsumerStatefulWidget {
  const CreateAccountView({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  ConsumerState<CreateAccountView> createState() => _CreateAccountViewState();
}

class _CreateAccountViewState extends ConsumerState<CreateAccountView> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _busy = false;
  String? _formError;
  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _confirmError;

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _hasLength => _password.text.length >= 8;
  bool get _hasLetter => RegExp(r'[A-Za-z]').hasMatch(_password.text);
  bool get _hasNumber => RegExp(r'\d').hasMatch(_password.text);
  bool get _hasSymbol => RegExp(r'[^A-Za-z0-9]').hasMatch(_password.text);
  bool get _passwordOk => _hasLength && _hasLetter && _hasNumber && _hasSymbol;

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String email = _email.text.trim();
    final bool emailOk = email.contains('@') && email.contains('.');
    final String phone = _phone.text.replaceAll(RegExp(r'\D'), '');
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.nameRequired : null;
      _emailError = emailOk ? null : l10n.emailRequired;
      _phoneError = phone.length >= 9 ? null : l10n.phoneRequired;
      _confirmError = _password.text == _confirm.text && _passwordOk
          ? null
          : l10n.passwordsDoNotMatch;
    });
    if (_nameError != null ||
        _emailError != null ||
        _phoneError != null ||
        !_passwordOk ||
        _password.text != _confirm.text) {
      return;
    }
    setState(() {
      _busy = true;
      _formError = null;
    });
    final AuthAttempt attempt = await ref
        .read(authGatewayProvider)
        .register(
          email: email,
          password: _password.text,
          fullName: _name.text.trim(),
          phone: _phone.text,
        );
    if (!mounted) {
      return;
    }
    if (!attempt.entered) {
      setState(() {
        _busy = false;
        _formError = authAttemptMessage(l10n, attempt);
      });
      return;
    }
    final FarmerProfile current =
        ref.read(farmerProfileProvider).value ?? FarmerProfile.defaults;
    await ref
        .read(farmerProfileProvider.notifier)
        .save(
          current.copyWith(
            name: attempt.account?.fullName ?? _name.text.trim(),
          ),
        );
    await ref
        .read(farmerSessionProvider.notifier)
        .signIn(rememberEmail: true, email: email);
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AuthFrame(
      title: l10n.createAccount,
      subtitle: l10n.createAccountSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            label: l10n.fullNameRequired,
            controller: _name,
            icon: Icons.person_outline,
            textInputAction: TextInputAction.next,
            errorText: _nameError,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.emailRequiredLabel,
            controller: _email,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            errorText: _emailError,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.emailSignInHint,
            style: AppText.listSubtitle.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.phoneRequiredLabel,
            controller: _phone,
            prefixLabel: '🇪🇹  +251',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            errorText: _phoneError,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.passwordRequiredLabel,
            controller: _password,
            icon: Icons.lock_outline,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            suffixIcon: _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffix: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.confirmPasswordRequired,
            controller: _confirm,
            icon: Icons.lock_outline,
            obscureText: _obscureConfirm,
            textInputAction: TextInputAction.done,
            errorText: _confirmError,
            suffixIcon: _obscureConfirm
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffix: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              _Rule(met: _hasLength, label: l10n.passwordRuleLength),
              _Rule(met: _hasLetter, label: l10n.passwordRuleLetter),
              _Rule(met: _hasNumber, label: l10n.passwordRuleNumber),
              _Rule(met: _hasSymbol, label: l10n.passwordRuleSymbol),
            ],
          ),
          if (_formError != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_formError!, style: _formErrorStyle),
          ],
          const SizedBox(height: 20),
          AppButton(
            label: l10n.createAccount,
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: 16),
          AuthLinkLine(
            lead: l10n.alreadyHaveAccount,
            action: l10n.logIn,
            onTap: widget.onSignIn,
          ),
        ],
      ),
    );
  }
}

const TextStyle _formErrorStyle = TextStyle(
  fontFamily: AppTheme.fontFamily,
  color: AppColors.error,
  fontSize: 13,
  fontWeight: FontWeight.w500,
  height: 1.4,
);

String authAttemptMessage(AppLocalizations l10n, AuthAttempt attempt) {
  final String? server = attempt.message?.trim();
  if (server != null && server.isNotEmpty) {
    return server;
  }
  return switch (attempt.block) {
    AuthBlock.noSavedAccount => l10n.authNoSavedAccount,
    AuthBlock.storage => l10n.authStorageFailed,
    AuthBlock.unavailable => l10n.authUnavailable,
    AuthBlock.rejected || AuthBlock.none => l10n.authRejected,
  };
}

class _Rule extends StatelessWidget {
  const _Rule({required this.met, required this.label});

  final bool met;
  final String label;

  @override
  Widget build(BuildContext context) {
    final Color color = met ? AppColors.primary : AppTone.muted;
    return Text(
      '· $label',
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
    );
  }
}
