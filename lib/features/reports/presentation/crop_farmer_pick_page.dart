import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../auth/presentation/session_expired_dialog.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/farmer_picker_page.dart';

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
  Timer? _searchDebounce;
  int _loadId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        _load();
      }
    });
  }

  Future<void> _load() async {
    final int loadId = ++_loadId;
    final String searchText = _search.text.trim();
    if (mounted) {
      setState(() => _loading = true);
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted && loadId == _loadId) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!mounted || loadId != _loadId) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final String token = account?.token ?? '';
    if (token.isEmpty || accessTokenExpired(token)) {
      if (mounted && loadId == _loadId) {
        setState(() => _loading = false);
        SessionPrompt.show();
      }
      return;
    }
    try {
      final ApiResult listed = await DaServicesApi(
        ref.read(apiClientProvider),
      ).cropSurveyFarmers(searchText: searchText, pageSize: 50);
      if (!mounted || loadId != _loadId) {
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
      if (mounted && loadId == _loadId) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FarmerPickerPage.single(
      farmers: _farmers,
      searchController: _search,
      onSearchChanged: _onSearchChanged,
      loading: _loading,
      emptyText: AppLocalizations.of(context).cropFarmersEmpty,
    );
  }
}
