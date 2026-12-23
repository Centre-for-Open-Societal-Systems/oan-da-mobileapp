import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';
import '../../visits/presentation/visit_widgets.dart';

/// Outcome form for a visit that is already in progress.
class LogVisitOutcomePage extends ConsumerStatefulWidget {
  const LogVisitOutcomePage({
    super.key,
    required this.visitName,
    required this.purpose,
  });

  final String visitName;
  final String purpose;

  @override
  ConsumerState<LogVisitOutcomePage> createState() =>
      _LogVisitOutcomePageState();
}

class _LogVisitOutcomePageState extends ConsumerState<LogVisitOutcomePage> {
  late final TextEditingController _purpose = TextEditingController(
    text: widget.purpose,
  );
  final TextEditingController _response = TextEditingController();
  final TextEditingController _observed = TextEditingController();
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _purpose.dispose();
    _response.dispose();
    _observed.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .visit(widget.visitName);
      if (!mounted || !result.ok) {
        return;
      }
      final DaVisitDetail? detail = visitFromResponse(result.json);
      if (detail != null && detail.purpose.isNotEmpty) {
        _purpose.text = detail.purpose;
      }
    } on Object {
      return;
    }
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    final String purpose = _purpose.text.trim();
    final String response = _response.text.trim();
    final String observed = _observed.text.trim();
    if (purpose.isEmpty || response.isEmpty || observed.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).cancelRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .submitVisit(widget.visitName, <String, Object?>{
            'purpose': purpose,
            'farmer_response': response,
            'observed': observed,
            'next_action': <String, Object?>{'type': 'None'},
            'client_op_id': newClientOpId(),
          });
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(() {
          _saving = false;
          _error = result.message ?? '';
        });
        return;
      }
      final String message = result.message ?? '';
      if (message.isNotEmpty) {
        await openAppSuccessPage(context, title: message);
        if (!mounted) {
          return;
        }
      }
      Navigator.of(context).pop(message);
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.farmersLogOutcome, showReadScreen: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                AppTextField(
                  label: l10n.visitPurpose,
                  controller: _purpose,
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                AppTextField(label: l10n.farmerResponse, controller: _response),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.visitObserved,
                  controller: _observed,
                  maxLines: 3,
                ),
                if (_error.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    _error,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.priceDown,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                VisitActionButton(label: l10n.visitSubmit, onPressed: _submit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
