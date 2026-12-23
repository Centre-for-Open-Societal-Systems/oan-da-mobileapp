import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../auth/presentation/session_expired_dialog.dart';
import '../../da/data/da_services.dart';

/// Farmer list for crop sown survey. Returns the chosen [RegistryFarmer].
class CropFarmerPickPage extends ConsumerStatefulWidget {
  const CropFarmerPickPage({super.key});

  @override
  ConsumerState<CropFarmerPickPage> createState() => _CropFarmerPickPageState();
}

class _CropFarmerPickPageState extends ConsumerState<CropFarmerPickPage> {
  final TextEditingController _search = TextEditingController();
  List<RegistryFarmer> _farmers = const <RegistryFarmer>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final String token = account?.token ?? '';
    if (token.isEmpty || accessTokenExpired(token)) {
      if (mounted) {
        setState(() => _loading = false);
        SessionPrompt.show();
      }
      return;
    }
    try {
      final ApiResult listed = await DaServicesApi(
        ref.read(apiClientProvider),
      ).cropSurveyFarmersAll();
      if (!mounted) {
        return;
      }
      if (!listed.ok && listed.status == ApiStatus.unauthorized) {
        setState(() => _loading = false);
        SessionPrompt.show();
        return;
      }
      setState(() {
        _farmers = listed.ok
            ? farmersFromResponse(listed.json)
            : const <RegistryFarmer>[];
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  bool _matches(RegistryFarmer farmer, String query) {
    final String haystack = <String>[
      farmer.name,
      farmer.regId,
      farmer.farmerId,
      farmer.phone,
      farmer.kebele,
      farmer.woreda,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }

  String _rowId(RegistryFarmer farmer) {
    if (farmer.regId.trim().isNotEmpty) {
      return farmer.regId.trim();
    }
    return farmer.farmerId.trim();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<RegistryFarmer> shown = <RegistryFarmer>[
      for (final RegistryFarmer farmer in _farmers)
        if (query.isEmpty || _matches(farmer, query)) farmer,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LightAppBar(title: l10n.cropFarmerPickTitle, showReadScreen: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: ListenableBuilder(
              listenable: _search,
              builder: (BuildContext context, Widget? _) {
                final bool filled = AppFieldStyle.hasText(_search.text);
                return TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: AppFieldStyle.textStyle(filled),
                  decoration: AppFieldStyle.decoration(
                    filled: filled,
                    hintText: l10n.raiseFarmerSearchHint,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : shown.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.cropFarmersEmpty,
                        textAlign: TextAlign.center,
                        style: AppText.listSubtitle,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final RegistryFarmer farmer = shown[index];
                      final String id = _rowId(farmer);
                      final String meta = <String>[
                        id,
                        farmer.kebele.trim(),
                        farmer.woreda.trim(),
                      ].where((String part) => part.isNotEmpty).join(' · ');
                      return Material(
                        color: AppColors.statusFill,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                        ),
                        child: InkWell(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                          onTap: () => Navigator.of(context).pop(farmer),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  farmer.name,
                                  style: AppText.listTitle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                if (meta.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Text(
                                    meta,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
