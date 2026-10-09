import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'weather_models.dart';
import 'weather_providers.dart';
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
    final String? selectedId = ref.watch(selectedCityProvider).value?.id;
    return WeatherScaffold(
      title: l10n.weatherCity,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(hintText: l10n.searchCities),
              onChanged: (String value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: catalog.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const SizedBox.shrink(),
              data: (List<City> cities) {
                final String needle = _query.trim().toLowerCase();
                final List<City> visible = <City>[
                  for (final City city in cities)
                    if (needle.isEmpty ||
                        city.name.toLowerCase().contains(needle))
                      city,
                ];
                if (visible.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.noCitiesFound,
                      style: AppText.listSubtitle,
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (BuildContext context, int index) {
                    final City city = visible[index];
                    final bool selected = city.id == selectedId;
                    return Semantics(
                      button: true,
                      selected: selected,
                      label: city.name,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () async {
                          await ref
                              .read(selectedCityProvider.notifier)
                              .select(city);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    city.name,
                                    style: AppText.listTitle,
                                  ),
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check,
                                    color: AppColors.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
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
