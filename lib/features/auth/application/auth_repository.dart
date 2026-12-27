import '../../../core/network/api_result.dart';
import '../../../core/sync/connectivity_port.dart';
import '../../da/data/da_services.dart';
import '../data/auth_api.dart';
import '../data/local_account.dart';

/// Why a sign-in or registration stayed on the form.
enum AuthBlock { none, noSavedAccount, rejected, unavailable, storage }

/// Local account is written first. The network updates it when it can.
class AuthAttempt {
  const AuthAttempt.enter(this.account, {required this.localOnly})
    : entered = true,
      message = null,
      block = AuthBlock.none;

  const AuthAttempt.stay(this.block, {this.message})
    : entered = false,
      localOnly = false,
      account = null;

  final bool entered;
  final bool localOnly;
  final LocalAccount? account;
  final String? message;
  final AuthBlock block;
}

abstract class AuthGateway {
  Future<AuthAttempt> login({required String email, required String password});

  /// Development-agent sign-in. Test doubles keep using [login].
  Future<AuthAttempt> agentLogin({
    required String email,
    required String password,
  }) {
    return login(email: email, password: password);
  }

  Future<AuthAttempt> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  });
}

class AuthRepository implements AuthGateway {
  AuthRepository({
    required this.api,
    required this.accounts,
    required this.connectivity,
  });

  final AuthApi api;
  final AccountStore accounts;
  final ConnectivityPort connectivity;

  @override
  Future<AuthAttempt> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    final LocalAccount draft = _draft(
      email: email,
      password: password,
      fullName: fullName,
      phone: farmerPhoneNumber(phone),
    );
    if (!await _save(draft)) {
      return const AuthAttempt.stay(AuthBlock.storage);
    }
    if (!await connectivity.isOnline) {
      return AuthAttempt.enter(draft, localOnly: true);
    }
    final ApiResult result = await api.register(
      email: draft.email,
      password: password,
      fullName: draft.fullName,
      phone: draft.phone,
    );
    return _afterRemote(
      draft: draft,
      result: result,
      allowLocalEntry: true,
      portal: await _portal(draft.email, password, result),
    );
  }

  @override
  Future<AuthAttempt> login({
    required String email,
    required String password,
  }) async {
    final LocalAccount? saved = await accounts.read();
    final bool localMatch = _matches(saved, email, password);
    if (!await connectivity.isOnline) {
      if (localMatch && saved != null) {
        return AuthAttempt.enter(saved, localOnly: true);
      }
      return const AuthAttempt.stay(AuthBlock.noSavedAccount);
    }
    final ApiResult result = await api.login(email: email, password: password);
    final LocalAccount draft = localMatch && saved != null
        ? saved
        : _draft(email: email, password: password);
    if (result.status == ApiStatus.unauthorized &&
        localMatch &&
        saved != null &&
        saved.pending) {
      final ApiResult created = await api.register(
        email: saved.email,
        password: password,
        fullName: saved.fullName,
        phone: saved.phone,
      );
      return _afterRemote(
        draft: saved,
        result: created,
        allowLocalEntry: true,
        portal: await _portal(saved.email, password, created),
      );
    }
    return _afterRemote(
      draft: draft,
      result: result,
      allowLocalEntry: localMatch,
      portal: await _portal(draft.email, password, result),
    );
  }

  @override
  Future<AuthAttempt> agentLogin({
    required String email,
    required String password,
  }) async {
    final LocalAccount? saved = await accounts.read();
    final bool localMatch = _matches(saved, email, password);
    if (!await connectivity.isOnline) {
      if (localMatch && saved != null && _liveToken(saved.token)) {
        return AuthAttempt.enter(saved, localOnly: true);
      }
      return const AuthAttempt.stay(AuthBlock.noSavedAccount);
    }
    final ApiResult result = await api.agentLogin(
      email: email,
      password: password,
    );
    final LocalAccount draft = localMatch && saved != null
        ? saved
        : _draft(email: email, password: password);
    final String issued = result.token ?? '';
    if (!result.ok) {
      return _afterRemote(
        draft: draft,
        result: result,
        allowLocalEntry: localMatch && _liveToken(draft.token),
      );
    }
    if (!_liveToken(issued)) {
      return const AuthAttempt.stay(AuthBlock.rejected);
    }
    final DaAgent? signedIn = agentFromLogin(result.json);
    final String signedInPhone = agentPhoneFromMe(result.json);
    LocalAccount account = draft.copyWith(
      fullName: _named(signedIn?.name, draft.fullName),
      phone: signedInPhone.isNotEmpty ? signedInPhone : draft.phone,
      role: _named(signedIn?.roleLabel, draft.role),
      kebele: signedIn?.kebele ?? draft.kebele,
      woreda: signedIn?.woreda ?? draft.woreda,
      region: signedIn?.region ?? draft.region,
      token: issued,
      sessionId: result.sessionId ?? '',
      csrfToken: _csrf(result.json),
      pending: false,
      serverBody: result.body,
    );
    if (!await _save(account)) {
      return const AuthAttempt.stay(AuthBlock.storage);
    }
    final ApiResult me = await api.agentProfile();
    final DaAgent? profile = agentFromMe(me.json);
    final String profilePhone = agentPhoneFromMe(me.json);
    if (profile != null) {
      account = account.copyWith(
        fullName: _named(profile.name, account.fullName),
        phone: profilePhone.isNotEmpty ? profilePhone : account.phone,
        role: _named(profile.roleLabel, account.role),
        kebele: _named(profile.kebele, account.kebele),
        woreda: _named(profile.woreda, account.woreda),
        region: _named(profile.region, account.region),
        daId: _named(profile.daId, account.daId),
      );
      if (!await _save(account)) {
        return const AuthAttempt.stay(AuthBlock.storage);
      }
    }
    return AuthAttempt.enter(account, localOnly: false);
  }

  Future<ApiResult?> _portal(
    String email,
    String password,
    ApiResult result,
  ) async {
    if (!result.ok) {
      return null;
    }
    final ApiResult portal = await api.portalLogin(
      email: email,
      password: password,
    );
    if (!portal.ok) {
      return null;
    }
    return portal;
  }

  Future<AuthAttempt> _afterRemote({
    required LocalAccount draft,
    required ApiResult result,
    required bool allowLocalEntry,
    ApiResult? portal,
  }) async {
    if (result.ok) {
      final String? serverName = _serverName(result.json);
      final LocalAccount synced = draft.copyWith(
        fullName: serverName ?? draft.fullName,
        token: result.token ?? draft.token,
        sessionId: result.sessionId ?? draft.sessionId,
        authToken: portal?.authToken ?? result.authToken ?? draft.authToken,
        refreshToken:
            portal?.refreshToken ?? result.refreshToken ?? draft.refreshToken,
        pending: false,
        serverBody: result.body,
      );
      if (!await _save(synced)) {
        return const AuthAttempt.stay(AuthBlock.storage);
      }
      return AuthAttempt.enter(synced, localOnly: false);
    }
    final bool unreachable =
        result.status == ApiStatus.offline || result.status == ApiStatus.server;
    if (unreachable && allowLocalEntry) {
      return AuthAttempt.enter(draft, localOnly: true);
    }
    if (unreachable) {
      return AuthAttempt.stay(AuthBlock.unavailable, message: result.message);
    }
    return AuthAttempt.stay(AuthBlock.rejected, message: result.message);
  }

  LocalAccount _draft({
    required String email,
    required String password,
    String fullName = '',
    String phone = '',
  }) {
    return LocalAccount(
      email: email.trim().toLowerCase(),
      fullName: fullName.trim(),
      phone: phone,
      passwordHash: hashFarmerPassword(email, password),
    );
  }

  bool _matches(LocalAccount? saved, String email, String password) {
    if (saved == null) {
      return false;
    }
    return saved.email == email.trim().toLowerCase() &&
        saved.passwordHash == hashFarmerPassword(email, password);
  }

  Future<bool> _save(LocalAccount account) async {
    try {
      await accounts.save(account);
      return true;
    } on Object {
      return false;
    }
  }

  static bool _liveToken(String token) {
    return token.isNotEmpty && !accessTokenExpired(token);
  }

  static String _csrf(Map<String, Object?>? json) {
    final Object? data = json?['data'];
    if (data is! Map) {
      return '';
    }
    final Object? value = data['csrf_token'];
    if (value is! String) {
      return '';
    }
    return value.trim();
  }

  static String _named(String? next, String fallback) {
    final String value = next?.trim() ?? '';
    if (value.isEmpty) {
      return fallback;
    }
    return value;
  }

  static String? _serverName(Map<String, Object?>? json) {
    if (json == null) {
      return null;
    }
    for (final String key in <String>['full_name', 'fullName', 'name']) {
      final Object? value = json[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    final Object? user = json['user'] ?? json['data'];
    if (user is Map) {
      return _serverName(<String, Object?>{
        for (final MapEntry<Object?, Object?> entry in user.entries)
          entry.key.toString(): entry.value,
      });
    }
    return null;
  }
}
