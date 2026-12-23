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
import '../../../core/widgets/app_success_page.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../profile/data/profile_api.dart';
import '../../weather/presentation/weather_scaffold.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _created = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _hideCurrent = true;
  bool _hideCreated = true;
  bool _hideConfirm = true;
  String? _currentError;
  String? _confirmError;
  String? _formError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _created.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _current.dispose();
    _created.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _hasLength => _created.text.length >= 8;
  bool get _hasNumber => RegExp(r'\d').hasMatch(_created.text);
  bool get _hasLetter => RegExp(r'[A-Za-z]').hasMatch(_created.text);
  bool get _passwordOk => _hasLength && _hasNumber && _hasLetter;

  Future<void> _update() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String current = _current.text;
    final String created = _created.text;
    final bool currentMissing = current.isEmpty;
    final bool mismatch = created != _confirm.text;
    setState(() {
      _currentError = currentMissing ? l10n.passwordRequired : null;
      _confirmError = _passwordOk && mismatch ? l10n.passwordsDoNotMatch : null;
      _formError = null;
    });
    if (currentMissing || !_passwordOk || mismatch) {
      return;
    }
    setState(() => _busy = true);
    final ProfileApi api = ProfileApi(ref.read(apiClientProvider));
    try {
      await ref.read(accountStoreProvider).keepSession(await api.refresh());
    } on Object {
      // The password request still runs with the current session.
    }
    final ApiResult result = await api.changePassword(
      currentPassword: current,
      newPassword: created,
    );
    if (!mounted) {
      return;
    }
    if (!result.ok || !passwordChanged(result.json)) {
      setState(() {
        _busy = false;
        _formError = result.message ?? l10n.passwordChangeFailed;
      });
      return;
    }
    final AccountStore store = ref.read(accountStoreProvider);
    final LocalAccount? account = await store.read();
    if (account != null) {
      await store.save(
        account.copyWith(
          passwordHash: hashFarmerPassword(account.email, created),
        ),
      );
    }
    if (!mounted) {
      return;
    }
    final String message =
        passwordChangedMessage(result.json) ?? l10n.passwordChanged;
    setState(() => _busy = false);
    final NavigatorState navigator = Navigator.of(context);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => AppSuccessPage(
          title: l10n.changePassword,
          message: message,
          onDone: () {
            navigator.pop();
            navigator.pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: BusyOverlay(
        busy: _busy,
        child: WeatherScaffold(
          title: l10n.security,
          body: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
            children: <Widget>[
              const Center(child: _LockBadge()),
              const SizedBox(height: 16),
              Text(
                l10n.changePassword,
                textAlign: TextAlign.center,
                style: AppText.welcome,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.changePasswordHint,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: l10n.currentPassword,
                controller: _current,
                hint: l10n.enterPassword,
                icon: Icons.lock_outline,
                obscureText: _hideCurrent,
                textInputAction: TextInputAction.next,
                errorText: _currentError,
                suffixIcon: _hideCurrent
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                onSuffix: () => setState(() => _hideCurrent = !_hideCurrent),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.createPassword,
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
              const SizedBox(height: 10),
              _Rule(met: _hasLength, label: l10n.passwordRuleLengthSentence),
              const SizedBox(height: 6),
              _Rule(met: _hasNumber, label: l10n.passwordRuleNumberSentence),
              const SizedBox(height: 6),
              _Rule(met: _hasLetter, label: l10n.passwordRuleLetterSentence),
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.confirmPassword,
                controller: _confirm,
                hint: l10n.reenterPassword,
                icon: Icons.lock_outline,
                obscureText: _hideConfirm,
                textInputAction: TextInputAction.done,
                errorText: _confirmError,
                suffixIcon: _hideConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                onSuffix: () => setState(() => _hideConfirm = !_hideConfirm),
              ),
              if (_formError != null) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  _formError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontFamilyFallback: AppTheme.fontFamilyFallback,
                    color: AppColors.error,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AppButton(
                label: l10n.updatePassword,
                onPressed: _busy ? null : _update,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.passwordOtpNote,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockBadge extends StatelessWidget {
  const _LockBadge();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greenBackground,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 72,
        child: Icon(Icons.lock_outline, color: AppColors.primary, size: 32),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.met, required this.label});

  final bool met;
  final String label;

  @override
  Widget build(BuildContext context) {
    final Color color = met ? AppColors.primary : AppTone.muted;
    return Row(
      children: <Widget>[
        Icon(Icons.check, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontFamilyFallback: AppTheme.fontFamilyFallback,
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
