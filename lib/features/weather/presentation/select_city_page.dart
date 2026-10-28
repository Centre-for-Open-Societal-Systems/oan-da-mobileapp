import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../../core/widgets/option_row.dart';
import '../application/saved_cities.dart';
import '../application/weather_providers.dart';
import '../data/weather_cities.dart';
import '../data/weather_models.dart';
import 'weather_scaffold.dart';

class SelectCityPage extends ConsumerStatefulWidget {
  const SelectCityPage({super.key});

  @override
  ConsumerState<SelectCityPage> createState() => _SelectCityPageState();
}

class _SelectCityPageState extends ConsumerState<SelectCityPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<City>> catalog = ref.watch(cityCatalogProvider);
    final List<City> saved =
        ref.watch(savedCitiesProvider).value ?? const <City>[];
    final Color background = AppTone.isDark
        ? AppColors.darkPage
        : AppColors.surface;
    return WeatherScaffold(
      title: l10n.selectCity,
      light: true,
      backgroundColor: background,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchCities,
                hintStyle: AppText.listSubtitle.copyWith(fontSize: 15),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.body,
                  size: 22,
                ),
                filled: true,
                fillColor: AppColors.statusFill,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: _searchBorder,
                enabledBorder: _searchBorder,
                focusedBorder: _searchBorder,
                disabledBorder: _searchBorder,
              ),
              onChanged: (String value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: catalog.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const SizedBox.shrink(),
              data: (List<City> cities) {
                return _CityList(
                  cities: cities,
                  saved: saved,
                  query: _query,
                  emptyLabel: l10n.noCitiesFound,
                  removeLabel: l10n.removeCity,
                  onAdd: (City city) {
                    ref.read(savedCitiesProvider.notifier).add(city);
                  },
                  onRemove: (City city) {
                    ref.read(savedCitiesProvider.notifier).remove(city);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

const OutlineInputBorder _searchBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  borderSide: BorderSide.none,
);

class _CityList extends StatelessWidget {
  const _CityList({
    required this.cities,
    required this.saved,
    required this.query,
    required this.emptyLabel,
    required this.removeLabel,
    required this.onAdd,
    required this.onRemove,
  });

  final List<City> cities;
  final List<City> saved;
  final String query;
  final String emptyLabel;
  final String Function(String name) removeLabel;
  final ValueChanged<City> onAdd;
  final ValueChanged<City> onRemove;

  @override
  Widget build(BuildContext context) {
    final String needle = query.trim().toLowerCase();
    bool matches(City city) {
      return needle.isEmpty || city.name.toLowerCase().contains(needle);
    }

    final City home = cityById(cities, City.defaultId);
    final Set<String> savedIds = <String>{
      for (final City city in saved) city.id,
    };
    final List<City> savedVisible = <City>[
      for (final City city in saved)
        if (matches(city)) city,
    ];
    final List<City> available = <City>[
      for (final City city in cities)
        if (city.id != City.defaultId &&
            !savedIds.contains(city.id) &&
            matches(city))
          city,
    ];
    final bool showHome = matches(home);
    if (!showHome && savedVisible.isEmpty && available.isEmpty) {
      return Center(child: Text(emptyLabel, style: AppText.listSubtitle));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: <Widget>[
        if (showHome) _HomeRow(city: home),
        for (final City city in savedVisible)
          _SavedRow(
            city: city,
            removeLabel: removeLabel(city.name),
            onRemove: () => onRemove(city),
          ),
        for (final City city in available) ...<Widget>[
          const SizedBox(height: 8),
          _AvailableRow(city: city, onAdd: () => onAdd(city)),
        ],
      ],
    );
  }
}

class _HomeRow extends StatelessWidget {
  const _HomeRow({required this.city});

  final City city;

  @override
  Widget build(BuildContext context) {
    return OptionRow(title: city.name, selected: true, plain: true);
  }
}

class _SavedRow extends StatelessWidget {
  const _SavedRow({
    required this.city,
    required this.removeLabel,
    required this.onRemove,
  });

  final City city;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return OptionRow(
      title: city.name,
      plain: true,
      trailing: AccessibleTapTarget(
        semanticLabel: removeLabel,
        onTap: onRemove,
        child: const Icon(
          Icons.delete_outline,
          color: AppColors.priceDown,
          size: 22,
        ),
      ),
    );
  }
}

class _AvailableRow extends StatelessWidget {
  const _AvailableRow({required this.city, required this.onAdd});

  final City city;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return OptionRow(title: city.name, bordered: true, onTap: onAdd);
  }
}
