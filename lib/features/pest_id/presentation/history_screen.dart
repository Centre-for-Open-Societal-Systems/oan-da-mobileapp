import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../application/pest_id_providers.dart';
import '../domain/pest_prediction.dart';
import 'widgets/pest_widgets.dart';

/// Saved identifications, plus the crop examples shown on this screen.
class PestHistoryScreen extends ConsumerStatefulWidget {
  const PestHistoryScreen({super.key});

  @override
  ConsumerState<PestHistoryScreen> createState() => _PestHistoryScreenState();
}

class _PestHistoryScreenState extends ConsumerState<PestHistoryScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String? _crop;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<PestHistoryEntry>> history = ref.watch(
      historyControllerProvider,
    );
    final bool hasMore = ref.watch(historyControllerProvider.notifier).hasMore;
    final List<_ResultCard> cards = _visible(
      l10n,
      history.value ?? const <PestHistoryEntry>[],
    );
    final List<String?> filters = <String?>[
      null,
      l10n.cropMaize,
      l10n.cropWheat,
      l10n.cropCoffee,
      l10n.cropTeff,
    ];

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          mainAxisAlignment: .start,
          crossAxisAlignment: .start,
          children: <Widget>[
            ScreenAppBar(
              title: l10n.previousResults,
              spoken: <String>[
                l10n.previousResults,
                l10n.searchPestHistory,
                l10n.pestFilterAll,
                l10n.fallArmyworm,
                l10n.pestSavedOnDevice,
              ].join('. '),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: l10n.searchPestHistory,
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
            const SizedBox(height: 12),
            ChipStrip(
              labels: <String>[
                l10n.pestFilterAll,
                l10n.cropMaize,
                l10n.cropWheat,
                l10n.cropCoffee,
                l10n.cropTeff,
              ],
              selectedIndex: filters.indexOf(_crop),
              onSelected: (int index) => setState(() => _crop = filters[index]),
            ),
            if (history.hasError)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(l10n.storageError, style: AppText.listTitle),
              ),
            Expanded(
              child: cards.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.pestHistoryEmpty,
                          style: AppText.listTitle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      itemCount: cards.length + (hasMore ? 1 : 0),
                      itemBuilder: (BuildContext context, int index) {
                        if (index >= cards.length) {
                          return IconButton(
                            tooltip: l10n.pestHistory,
                            onPressed: () {
                              ref
                                  .read(historyControllerProvider.notifier)
                                  .loadMore();
                            },
                            icon: const Icon(Icons.expand_more),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ResultTile(
                            card: cards[index],
                            high: l10n.weatherSeverityHigh,
                            medium: l10n.severityMedium,
                            low: l10n.severityLow,
                          ),
                        );
                      },
                    ),
            ),
            PestOfflineBar(label: l10n.pestSavedOnDevice),
          ],
        ),
      ),
    );
  }

  List<_ResultCard> _visible(
    AppLocalizations l10n,
    List<PestHistoryEntry> saved,
  ) {
    final String query = _query.trim().toLowerCase();
    final List<_ResultCard> all = <_ResultCard>[
      for (final PestHistoryEntry entry in saved) _fromSaved(l10n, entry),
      ..._examples(l10n),
    ];
    return all.where((_ResultCard card) {
      final bool cropMatches = _crop == null || card.crop == _crop;
      if (!cropMatches) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return card.name.toLowerCase().contains(query) ||
          card.crop.toLowerCase().contains(query) ||
          card.date.toLowerCase().contains(query);
    }).toList();
  }

  List<_ResultCard> _examples(AppLocalizations l10n) {
    return <_ResultCard>[
      _ResultCard(
        name: l10n.fallArmyworm,
        crop: l10n.cropMaize,
        level: _Level.high,
      ),
      _ResultCard(
        name: l10n.leafSpotDisease,
        crop: l10n.cropWheat,
        level: _Level.medium,
      ),
      _ResultCard(name: l10n.aphidName, crop: l10n.cropWheat, level: _Level.low),
      _ResultCard(
        name: l10n.rustDisease,
        crop: l10n.cropCowpea,
        level: _Level.medium,
      ),
    ];
  }
}

_ResultCard _fromSaved(AppLocalizations l10n, PestHistoryEntry entry) {
  final int percent = entry.prediction.confidencePercent;
  final _Level level = percent >= 80
      ? _Level.high
      : percent >= 50
      ? _Level.medium
      : _Level.low;
  final DateTime date = DateTime.fromMillisecondsSinceEpoch(entry.createdAtMs);
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return _ResultCard(
    name: _className(l10n, entry.prediction.classId),
    crop: _classCrop(l10n, entry.prediction.classId),
    level: level,
    imagePath: entry.imagePath,
    date: '${date.year}-$month-$day',
  );
}

String _className(AppLocalizations l10n, String classId) {
  return switch (classId) {
    'pod_borer' => l10n.podBorerName,
    'fall_armyworm' => l10n.fallArmyworm,
    'aphid' => l10n.aphidName,
    'rust' => l10n.rustDisease,
    _ => classId.replaceAll('_', ' '),
  };
}

String _classCrop(AppLocalizations l10n, String classId) {
  return switch (classId) {
    'fall_armyworm' => l10n.cropMaize,
    'aphid' => l10n.cropWheat,
    'rust' => l10n.cropCowpea,
    _ => '',
  };
}

enum _Level { high, medium, low }

class _ResultCard {
  const _ResultCard({
    required this.name,
    required this.crop,
    required this.level,
    this.imagePath,
    this.date = '',
  });

  final String name;
  final String crop;
  final _Level level;
  final String? imagePath;
  final String date;
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.card,
    required this.high,
    required this.medium,
    required this.low,
  });

  final _ResultCard card;
  final String high;
  final String medium;
  final String low;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color ink, String label) = switch (card.level) {
      _Level.high => (AppColors.highBadgeFill, AppColors.error, high),
      _Level.medium => (AppColors.warningFill, AppColors.warningText, medium),
      _Level.low => (
        AppColors.greenBackground,
        AppColors.toggleOnEnd,
        low,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            _Leading(imagePath: card.imagePath),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(card.name, style: AppText.listTitle),
                  const SizedBox(height: 2),
                  Text(card.crop, style: AppText.listSubtitle),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: const BorderRadius.all(Radius.circular(20)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  label,
                  style: AppText.listSubtitle.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Leading extends StatelessWidget {
  const _Leading({this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final String? path = imagePath;
    if (path != null && path.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        child: Image.file(
          File(path),
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          cacheWidth: 80,
          cacheHeight: 80,
          filterQuality: FilterQuality.low,
          errorBuilder: (_, _, _) => const _SunMark(),
        ),
      );
    }
    return const _SunMark();
  }
}

class _SunMark extends StatelessWidget {
  const _SunMark();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Icon(
          Icons.wb_sunny_outlined,
          color: AppColors.primary,
          size: 20,
        ),
      ),
    );
  }
}

const OutlineInputBorder _searchBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  borderSide: BorderSide.none,
);
