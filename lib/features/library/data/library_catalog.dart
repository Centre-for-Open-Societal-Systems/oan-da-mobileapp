import '../../../core/l10n/app_localizations.dart';

class LibraryResource {
  const LibraryResource({
    required this.id,
    required this.kind,
    required this.duration,
    this.sizeLabel = '',
  });

  final String id;

  /// guide, video, or tip.
  final String kind;
  final String duration;
  final String sizeLabel;
}

class LibraryStep {
  const LibraryStep({required this.title, required this.body});

  final String title;
  final String body;
}

const List<String> libraryFilters = <String>['all', 'guides', 'videos', 'tips'];

const List<LibraryResource> libraryResources = <LibraryResource>[
  LibraryResource(id: 'teff', kind: 'guide', duration: '6 min read'),
  LibraryResource(
    id: 'compost',
    kind: 'video',
    duration: '8 min',
    sizeLabel: '8MB',
  ),
  LibraryResource(id: 'maize', kind: 'tip', duration: '2 min'),
  LibraryResource(id: 'soil', kind: 'guide', duration: '10 min read'),
  LibraryResource(
    id: 'drip',
    kind: 'video',
    duration: '12 min',
    sizeLabel: '12MB',
  ),
  LibraryResource(id: 'coffee', kind: 'tip', duration: '3 min'),
];

bool libraryMatches(String kind, String filter) {
  return switch (filter) {
    'guides' => kind == 'guide',
    'videos' => kind == 'video',
    'tips' => kind == 'tip',
    _ => true,
  };
}

String libraryFilterLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'guides' => l10n.libraryFilterGuides,
    'videos' => l10n.libraryFilterVideos,
    'tips' => l10n.libraryFilterTips,
    _ => l10n.libraryFilterAll,
  };
}

String libraryKindLabel(AppLocalizations l10n, String kind) {
  return switch (kind) {
    'video' => l10n.libraryVideo,
    'tip' => l10n.libraryTip,
    _ => l10n.libraryGuide,
  };
}

String libraryTitle(AppLocalizations l10n, String id) {
  return switch (id) {
    'compost' => l10n.libraryCompost,
    'maize' => l10n.libraryMaize,
    'soil' => l10n.librarySoil,
    'drip' => l10n.libraryDrip,
    'coffee' => l10n.libraryCoffee,
    _ => l10n.libraryTeff,
  };
}

String libraryHeadline(AppLocalizations l10n, LibraryResource item) {
  return switch (item.id) {
    'maize' => l10n.libraryMaizeHeadline,
    'coffee' => l10n.libraryCoffeeHeadline,
    _ => libraryTitle(l10n, item.id),
  };
}

String libraryListMeta(AppLocalizations l10n, LibraryResource item) {
  if (item.kind == 'tip') {
    return l10n.libraryTip;
  }
  return '${libraryKindLabel(l10n, item.kind)} · ${item.duration}';
}

String libraryDetailMeta(AppLocalizations l10n, LibraryResource item) {
  return switch (item.kind) {
    'video' =>
      '${l10n.libraryVideo} · ${item.duration} · ${l10n.libraryLowQuality}',
    'tip' => '${l10n.libraryQuickTip} · ${item.duration}',
    _ => libraryListMeta(l10n, item),
  };
}

String libraryBody(AppLocalizations l10n, String id) {
  return switch (id) {
    'compost' => l10n.libraryCompostTranscript,
    'maize' => l10n.libraryMaizeBody,
    'soil' => l10n.librarySoilBody,
    'drip' => l10n.libraryDripBody,
    'coffee' => l10n.libraryCoffeeBody,
    _ => l10n.libraryTeffBody,
  };
}

List<LibraryStep> librarySteps(AppLocalizations l10n, String id) {
  return switch (id) {
    'maize' => <LibraryStep>[
      LibraryStep(title: l10n.libraryStepSeedbed, body: l10n.libraryMaizeStep1),
      LibraryStep(
        title: l10n.libraryMaizeStep2,
        body: l10n.libraryMaizeStep2Body,
      ),
      LibraryStep(
        title: l10n.libraryMaizeStep3,
        body: l10n.libraryMaizeStep3Body,
      ),
    ],
    'soil' => <LibraryStep>[
      LibraryStep(
        title: l10n.librarySoilStep1,
        body: l10n.librarySoilStep1Body,
      ),
      LibraryStep(
        title: l10n.librarySoilStep2,
        body: l10n.librarySoilStep2Body,
      ),
      LibraryStep(
        title: l10n.librarySoilStep3,
        body: l10n.librarySoilStep3Body,
      ),
    ],
    'coffee' => <LibraryStep>[
      LibraryStep(
        title: l10n.libraryCoffeeStep1,
        body: l10n.libraryCoffeeStep1Body,
      ),
      LibraryStep(
        title: l10n.libraryCoffeeStep2,
        body: l10n.libraryCoffeeStep2Body,
      ),
      LibraryStep(
        title: l10n.libraryCoffeeStep3,
        body: l10n.libraryCoffeeStep3Body,
      ),
    ],
    'teff' => <LibraryStep>[
      LibraryStep(
        title: l10n.libraryStepSeedbed,
        body: l10n.libraryStepSeedbedBody,
      ),
      LibraryStep(title: l10n.libraryStepSow, body: l10n.libraryStepSowBody),
      LibraryStep(
        title: l10n.libraryStepLocal,
        body: l10n.libraryStepLocalBody,
      ),
    ],
    _ => const <LibraryStep>[],
  };
}
