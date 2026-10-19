import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Income-data consent. Crop and land consents stay on for scoring.
class CreditConsent extends Notifier<bool> {
  @override
  bool build() => false;

  void grant() => state = true;

  void setGranted(bool value) => state = value;
}

final incomeConsentProvider = NotifierProvider<CreditConsent, bool>(
  CreditConsent.new,
);
