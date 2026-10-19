import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';

/// One farmer account kept on the phone. The password is stored as a hash.
class LocalAccount {
  const LocalAccount({
    required this.email,
    required this.fullName,
    required this.phone,
    required this.passwordHash,
    this.role = farmerRole,
    this.token = '',
    this.sessionId = '',
    this.pending = true,
    this.serverBody = '',
  });

  static const String farmerRole = 'A2C Farmer';

  final String email;
  final String fullName;
  final String phone;
  final String passwordHash;
  final String role;
  final String token;
  final String sessionId;
  final bool pending;
  final String serverBody;

  LocalAccount copyWith({
    String? email,
    String? fullName,
    String? phone,
    String? passwordHash,
    String? role,
    String? token,
    String? sessionId,
    bool? pending,
    String? serverBody,
  }) {
    return LocalAccount(
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      token: token ?? this.token,
      sessionId: sessionId ?? this.sessionId,
      pending: pending ?? this.pending,
      serverBody: serverBody ?? this.serverBody,
    );
  }

  String encode() {
    return jsonEncode(<String, Object>{
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'passwordHash': passwordHash,
      'role': role,
      'token': token,
      'sessionId': sessionId,
      'pending': pending,
      'serverBody': serverBody,
    });
  }

  static LocalAccount? decode(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final Map<String, Object?> json = <String, Object?>{
        for (final MapEntry<Object?, Object?> entry in decoded.entries)
          if (entry.key is String) entry.key! as String: entry.value,
      };
      final String? email = _text(json['email']);
      final String? passwordHash = _text(json['passwordHash']);
      if (email == null || passwordHash == null) {
        return null;
      }
      return LocalAccount(
        email: email,
        fullName: _text(json['fullName']) ?? '',
        phone: _text(json['phone']) ?? '',
        passwordHash: passwordHash,
        role: _text(json['role']) ?? LocalAccount.farmerRole,
        token: _text(json['token']) ?? '',
        sessionId: _text(json['sessionId']) ?? '',
        pending: json['pending'] != false,
        serverBody: _text(json['serverBody']) ?? '',
      );
    } on Object {
      return null;
    }
  }
}

String hashFarmerPassword(String email, String password) {
  final List<int> bytes = utf8.encode(
    '${email.trim().toLowerCase()}|$password',
  );
  return sha256.convert(bytes).toString();
}

/// `+251` plus the national number, matching the register API.
String farmerPhoneNumber(String raw) {
  String digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('251')) {
    return '+$digits';
  }
  if (digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  return '+251$digits';
}

class AccountStore implements ApiCredentials {
  AccountStore(this.database);

  static const String storageKey = 'local_farmer_account';

  final AppDatabase database;

  Future<LocalAccount?> read() async {
    final String? raw = await database.readSetting(storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    return LocalAccount.decode(raw);
  }

  Future<void> save(LocalAccount account) {
    return database.writeSetting(storageKey, account.encode());
  }

  Future<void> clear() {
    return database.writeSetting(storageKey, '');
  }

  /// Drops the server session and keeps the account for the next offline sign-in.
  Future<void> clearSecrets() async {
    final LocalAccount? current = await read();
    if (current == null) {
      return;
    }
    await save(current.copyWith(token: '', sessionId: ''));
  }

  @override
  Future<String?> bearerToken() async {
    final String token = (await read())?.token ?? '';
    if (token.isEmpty) {
      return null;
    }
    return token;
  }

  @override
  Future<String?> sessionCookie() async {
    final String sid = (await read())?.sessionId ?? '';
    if (sid.isEmpty) {
      return null;
    }
    return 'sid=$sid';
  }
}

final accountStoreProvider = Provider<AccountStore>((Ref ref) {
  return AccountStore(ref.watch(appDatabaseProvider));
});

String? _text(Object? value) {
  if (value is! String) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}
