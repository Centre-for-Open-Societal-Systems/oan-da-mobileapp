import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Cross control that clears a search field. Hidden while the field is empty.
class SearchClearButton extends StatelessWidget {
  const SearchClearButton({
    super.key,
    required this.controller,
    this.onCleared,
  });

  final TextEditingController controller;
  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        if (controller.text.isEmpty) {
          return const SizedBox.shrink();
        }
        final AppLocalizations l10n = AppLocalizations.of(context);
        return IconButton(
          key: const Key('search-clear'),
          tooltip: l10n.searchClear,
          style: IconButton.styleFrom(
            minimumSize: const Size(32, 32),
            fixedSize: const Size(32, 32),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.primary,
            side: BorderSide.none,
            elevation: 0,
          ),
          onPressed: () {
            controller.clear();
            onCleared?.call();
          },
          icon: const Icon(Icons.close, size: 18, color: AppColors.primary),
        );
      },
    );
  }
}
