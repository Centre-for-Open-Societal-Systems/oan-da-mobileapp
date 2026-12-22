/// Bundled sample legal and support documents for the About screen.
enum LegalDocumentKind { terms, licenses, privacy, help }

/// Asset path for [kind] in the current language.
String legalDocumentAsset(LegalDocumentKind kind, {required bool amharic}) {
  final String suffix = amharic ? 'am' : 'en';
  return switch (kind) {
    LegalDocumentKind.terms => 'assets/legal/terms_$suffix.txt',
    LegalDocumentKind.licenses => 'assets/legal/licenses_$suffix.txt',
    LegalDocumentKind.privacy => 'assets/legal/privacy_$suffix.txt',
    LegalDocumentKind.help => 'assets/legal/help_$suffix.txt',
  };
}
