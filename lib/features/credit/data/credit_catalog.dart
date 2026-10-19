class LoanProduct {
  const LoanProduct({
    required this.id,
    required this.name,
    required this.shortName,
    required this.categoryId,
    required this.amount,
    required this.apr,
    required this.interest,
    required this.tenure,
    required this.needsIncomeConsent,
  });

  final String id;
  final String name;
  final String shortName;
  final String categoryId;
  final String amount;
  final String apr;
  final String interest;
  final String tenure;
  final bool needsIncomeConsent;

  String get offerLine => '$amount ETB · $apr · $tenure';
}

class CreditApplication {
  const CreditApplication({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    this.statusLabel = '',
  });

  final String id;
  final String title;
  final String subtitle;

  /// underReview, approved, repaid, or open.
  final String status;

  /// API stage text, used when [status] is open.
  final String statusLabel;
}

const List<LoanProduct> loanProducts = <LoanProduct>[
  LoanProduct(
    id: 'seed',
    name: 'CBE Smallholder Seed Loan',
    shortName: 'CBE Seed Loan',
    categoryId: 'seed',
    amount: '5,000–25,000',
    apr: '8.5% APR',
    interest: '8.5% p.a.',
    tenure: '12 months',
    needsIncomeConsent: false,
  ),
  LoanProduct(
    id: 'input',
    name: 'CBE Agri Input Finance',
    shortName: 'CBE Agri Input',
    categoryId: 'input',
    amount: '10,000–50,000',
    apr: '9.2% APR',
    interest: '9.2% p.a.',
    tenure: '18 months',
    needsIncomeConsent: true,
  ),
  LoanProduct(
    id: 'livestock',
    name: 'CBE Pastoralist Livestock Loan',
    shortName: 'CBE Livestock',
    categoryId: 'livestock',
    amount: '20,000–150,000',
    apr: '9% APR',
    interest: '9% p.a.',
    tenure: '24 months',
    needsIncomeConsent: false,
  ),
];

const List<CreditApplication> creditApplications = <CreditApplication>[
  CreditApplication(
    id: 'APP-2026-042',
    title: 'CBE Seed Loan · 20,000 ETB',
    subtitle: '',
    status: 'underReview',
  ),
  CreditApplication(
    id: 'APP-2026-031',
    title: 'CBE Livestock · 5,000 ETB',
    subtitle: '',
    status: 'approved',
  ),
  CreditApplication(
    id: 'APP-2026-018',
    title: 'CBE Seed Loan · 15,000 ETB',
    subtitle: '',
    status: 'repaid',
  ),
];

const List<String> loanPurposes = <String>[
  'seeds',
  'fertilizer',
  'livestock',
  'equipment',
  'other',
];

List<LoanProduct> _offeredLoans = const <LoanProduct>[];

/// Keeps the latest catalog so a tapped offer still opens on the detail screen.
void rememberLoanOffers(List<LoanProduct> products) {
  _offeredLoans = products;
}

LoanProduct? loanById(String? id) {
  if (id == null) {
    return null;
  }
  for (final List<LoanProduct> source in <List<LoanProduct>>[
    _offeredLoans,
    loanProducts,
  ]) {
    for (final LoanProduct product in source) {
      if (product.id == id) {
        return product;
      }
    }
  }
  return null;
}

LoanProduct defaultLoan() => loanProducts.first;
