import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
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
import 'sign_in_landing_page.dart';

/// Welcome landing, sign-in, and create-account for the DA portal.
class FarmerAuthPage extends ConsumerStatefulWidget {
  const FarmerAuthPage({super.key});

  @override
  ConsumerState<FarmerAuthPage> createState() => _FarmerAuthPageState();
}

enum _AuthStep { landing, signIn }

class _FarmerAuthPageState extends ConsumerState<FarmerAuthPage> {
  _AuthStep _step = _AuthStep.landing;

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      _AuthStep.landing => SignInLandingPage(
        onSignIn: () => setState(() => _step = _AuthStep.signIn),
      ),
      _AuthStep.signIn => const SignInView(),
    };
  }
}

class SignInView extends ConsumerStatefulWidget {
  const SignInView({super.key});

  @override
  ConsumerState<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends ConsumerState<SignInView> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _remember = true;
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

  void _contactAdministrator() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AuthFrame.cream,
          title: Text(l10n.registerAccount, style: AppText.section),
          content: Text(
            l10n.contactAdministratorMessage,
            style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.logIn,
                style: const TextStyle(
                  color: AppColors.visitGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AuthFrame(
      title: l10n.farmerSignIn,
      subtitle: l10n.signInSubtitle,
      footer: AuthLinkLine(
        lead: l10n.newToOan,
        action: l10n.registerAccount,
        onTap: _contactAdministrator,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _AuthField(
            label: l10n.emailAddress,
            controller: _email,
            hint: l10n.emailHint,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            errorText: _emailError,
          ),
          const SizedBox(height: 18),
          _AuthField(
            label: l10n.password,
            controller: _password,
            hint: l10n.passwordHint,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            errorText: _passwordError,
            suffixIcon: _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffix: () => setState(() => _obscure = !_obscure),
          ),
          const SizedBox(height: 12),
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
                        color: _remember
                            ? AppColors.visitGreen
                            : AppColors.body,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.rememberMe,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            color: AppTone.muted,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            height: 1.2,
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
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.visitGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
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
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              style: ButtonStyle(
                elevation: const WidgetStatePropertyAll<double>(0),
                shadowColor: const WidgetStatePropertyAll<Color>(
                  Color(0x00000000),
                ),
                overlayColor: const WidgetStatePropertyAll<Color>(
                  Color(0x00000000),
                ),
                splashFactory: NoSplash.splashFactory,
                backgroundColor: WidgetStateProperty.resolveWith<Color>((
                  Set<WidgetState> states,
                ) {
                  if (states.contains(WidgetState.disabled)) {
                    return AppColors.disabledFill;
                  }
                  return AppColors.visitGreen;
                }),
                foregroundColor: const WidgetStatePropertyAll<Color>(
                  AppColors.onFilled,
                ),
                shape: const WidgetStatePropertyAll<OutlinedBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
                textStyle: const WidgetStatePropertyAll<TextStyle>(
                  TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              child: Text(l10n.continueToSignIn),
            ),
          ),
        ],
      ),
    );
  }
}

/// White outlined fields matching the cream sign-in form.
class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.errorText,
    this.obscureText = false,
    this.suffixIcon,
    this.onSuffix,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? errorText;
  final bool obscureText;
  final IconData? suffixIcon;
  final VoidCallback? onSuffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: AppColors.body,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.surface,
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: AppTheme.fontFamily,
              color: AppColors.fieldPlaceholder.withValues(alpha: 0.85),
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
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            suffixIcon: suffixIcon == null
                ? null
                : GestureDetector(
                    onTap: onSuffix,
                    behavior: HitTestBehavior.opaque,
                    child: Icon(
                      suffixIcon,
                      color: AppFieldStyle.caret,
                      size: 20,
                    ),
                  ),
            border: _border(const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: _border(const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: _border(
              const BorderSide(color: AppColors.visitGreen, width: 1.4),
            ),
            errorBorder: _border(const BorderSide(color: AppColors.error)),
            focusedErrorBorder: _border(
              const BorderSide(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(BorderSide side) {
    return OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      borderSide: side,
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
      footer: AuthLinkLine(
        lead: l10n.alreadyHaveAccount,
        action: l10n.logIn,
        onTap: widget.onSignIn,
      ),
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
