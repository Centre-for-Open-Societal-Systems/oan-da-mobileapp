import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_choice_chip.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/detail_line.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../../core/widgets/picker_field.dart';
import '../../../core/widgets/status_screen.dart';
import '../data/credit_catalog.dart';
import 'application_status_page.dart';
import 'loan_purpose_page.dart';

class ApplicationPage extends StatefulWidget {
  const ApplicationPage({super.key, this.productId});

  final String? productId;

  @override
  State<ApplicationPage> createState() => _ApplicationPageState();
}

class _ApplicationPageState extends State<ApplicationPage> {
  int _step = 0;
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _place;
  late final TextEditingController _land;
  late final TextEditingController _fayda;
  late final TextEditingController _amount;
  late final TextEditingController _duration;
  late final TextEditingController _crop;
  String _purpose = 'fertilizer';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _phone = TextEditingController();
    _place = TextEditingController();
    _land = TextEditingController();
    _fayda = TextEditingController();
    _amount = TextEditingController();
    _duration = TextEditingController();
    _crop = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_name.text.isEmpty) {
      _name.text = l10n.applicantName;
      _phone.text = l10n.applicantPhone;
      _place.text = l10n.applicantPlace;
      _land.text = l10n.applicantLand;
      _fayda.text = l10n.applicantFayda;
      _amount.text = l10n.applicationAmount;
      _duration.text = l10n.applicationDuration;
      _crop.text = l10n.applicationCrop;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _place.dispose();
    _land.dispose();
    _fayda.dispose();
    _amount.dispose();
    _duration.dispose();
    _crop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LoanProduct product = loanById(widget.productId) ?? defaultLoan();
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.applicationStepTitle(_step + 1)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                _StepBar(
                  labels: <String>[
                    l10n.stepDetails,
                    l10n.stepLoan,
                    l10n.stepReview,
                  ],
                  index: _step,
                  onSelected: (int index) => setState(() => _step = index),
                ),
                const SizedBox(height: 16),
                if (_step == 0) ..._details(l10n),
                if (_step == 1) ..._loan(l10n, product),
                if (_step == 2) ..._review(l10n, product),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _details(AppLocalizations l10n) {
    return <Widget>[
      NoticeBanner(
        data: NoticeBannerData(
          icon: Icons.verified_user_outlined,
          label: l10n.prefilledFayda,
          background: AppColors.greenBackground,
          foreground: AppColors.toggleOnEnd,
        ),
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: l10n.fieldFullName,
        controller: _name,
        icon: Icons.person_outline,
      ),
      const SizedBox(height: 14),
      AppTextField(label: l10n.fieldPhone, controller: _phone),
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.fieldWoreda,
        controller: _place,
        icon: Icons.location_on_outlined,
      ),
      const SizedBox(height: 14),
      AppTextField(label: l10n.fieldLandSize, controller: _land),
      const SizedBox(height: 14),
      AppTextField(label: l10n.fieldId, controller: _fayda),
      const SizedBox(height: 16),
      AppButton(
        label: l10n.continueAction,
        onPressed: () => setState(() => _step = 1),
      ),
    ];
  }

  List<Widget> _loan(AppLocalizations l10n, LoanProduct product) {
    return <Widget>[
      PickerField(
        label: l10n.fieldLoanProduct,
        hint: product.name,
        value: product.name,
        icon: Icons.account_balance_outlined,
      ),
      const SizedBox(height: 14),
      AppTextField(label: l10n.fieldAmountEtb, controller: _amount),
      const SizedBox(height: 14),
      PickerField(
        label: l10n.fieldPurpose,
        hint: purposeLabel(l10n, _purpose),
        value: purposeLabel(l10n, _purpose),
        trailing: Icons.keyboard_arrow_down,
        onTap: () => _pickPurpose(l10n),
      ),
      const SizedBox(height: 14),
      AppTextField(label: l10n.fieldDuration, controller: _duration),
      const SizedBox(height: 14),
      AppTextField(label: l10n.fieldPrimaryCrop, controller: _crop),
      const SizedBox(height: 16),
      AppButton(
        label: l10n.reviewApplication,
        onPressed: () => setState(() => _step = 2),
      ),
    ];
  }

  List<Widget> _review(AppLocalizations l10n, LoanProduct product) {
    final String amount = _amount.text.trim();
    return <Widget>[
      DetailLine(label: l10n.reviewProduct, value: product.shortName),
      DetailLine(
        label: l10n.reviewAmount,
        value: amount.contains('ETB') ? amount : '$amount ETB',
      ),
      DetailLine(
        label: l10n.reviewPurpose,
        value: purposeLabel(l10n, _purpose),
      ),
      DetailLine(label: l10n.reviewDuration, value: _duration.text.trim()),
      DetailLine(label: l10n.reviewApplicant, value: l10n.applicantShort),
      DetailLine(label: l10n.reviewBank, value: l10n.loanBank),
      const SizedBox(height: 12),
      Text(
        l10n.applicationNoteLabel(l10n.applicationNote),
        style: const TextStyle(color: AppColors.body, fontSize: 14),
      ),
      const SizedBox(height: 16),
      NoticeBanner(
        data: NoticeBannerData(
          icon: Icons.info_outline,
          label: l10n.cbeDecision,
          background: AppColors.warningFill,
          foreground: AppColors.warningText,
        ),
      ),
      const SizedBox(height: 16),
      AppButton(
        label: l10n.submitApplicationAction,
        onPressed: () {
          AppPrompts.submitApplication(
            context,
            message: '${product.shortName} · $amount ETB',
            onSubmitted: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StatusScreen(
                    icon: Icons.check,
                    title: l10n.applicationSubmitted,
                    message: l10n.applicationSubmittedMessage('APP-2026-042'),
                    primaryLabel: l10n.viewStatus,
                    onPrimary: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ApplicationStatusPage(),
                        ),
                      );
                    },
                    secondaryLabel: l10n.backToCredit,
                    onSecondary: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    ];
  }

  Future<void> _pickPurpose(AppLocalizations l10n) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => LoanPurposePage(selectedId: _purpose),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _purpose = id);
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({
    required this.labels,
    required this.index,
    required this.onSelected,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int step = 0; step < labels.length; step++) ...<Widget>[
          AppChoiceChip(
            label: labels[step],
            selected: step == index,
            onTap: () => onSelected(step),
          ),
          if (step != labels.length - 1)
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Divider(color: AppColors.buttonBorder, thickness: 1),
              ),
            ),
        ],
      ],
    );
  }
}
