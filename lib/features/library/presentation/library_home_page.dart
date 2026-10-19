import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/chip_strip.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../data/library_catalog.dart';
import 'library_resource_page.dart';

class LibraryHomePage extends StatefulWidget {
  const LibraryHomePage({super.key});

  @override
  State<LibraryHomePage> createState() => _LibraryHomePageState();
}

class _LibraryHomePageState extends State<LibraryHomePage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String filter = libraryFilters[_filter];
    final List<LibraryResource> items = <LibraryResource>[
      for (final LibraryResource item in libraryResources)
        if (libraryMatches(item.kind, filter)) item,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.library,
            spoken: <String>[
              l10n.library,
              l10n.libraryHeading,
              l10n.libraryIntro,
              l10n.libraryContent,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: <Widget>[
                const Icon(
                  Icons.menu_book_outlined,
                  color: AppColors.primary,
                  size: 42,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.libraryHeading,
                  textAlign: TextAlign.center,
                  style: AppText.pageTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.libraryIntro,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                SectionHeader(title: l10n.libraryContent),
                const SizedBox(height: 8),
                ChipStrip(
                  padding: EdgeInsets.zero,
                  labels: <String>[
                    for (final String id in libraryFilters)
                      libraryFilterLabel(l10n, id),
                  ],
                  selectedIndex: _filter,
                  onSelected: (int index) => setState(() => _filter = index),
                ),
                const SizedBox(height: 12),
                for (final LibraryResource item in items) ...<Widget>[
                  MenuRow(
                    icon: Icons.menu_book_outlined,
                    label: libraryTitle(l10n, item.id),
                    subtitle: libraryListMeta(l10n, item),
                    subtitleMaxLines: 1,
                    showChevron: false,
                    trailing: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: StatusPill(
                        label: libraryKindLabel(l10n, item.kind),
                        background: AppColors.greenBackground,
                        foreground: AppColors.toggleOnEnd,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LibraryResourcePage(id: item.id),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
