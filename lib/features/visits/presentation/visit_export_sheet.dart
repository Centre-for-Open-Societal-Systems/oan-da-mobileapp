import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import 'visit_widgets.dart';

/// Format picker opened from Export. Returns the chosen label, or null when dismissed.
Future<String?> showVisitExportSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<String> formats = <String>[
    l10n.exportCsv,
    l10n.exportPdf,
    l10n.exportExcel,
  ];
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.screenBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      String selected = formats.first;
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: DecoratedBox(
                decoration: visitCardDecoration(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (
                        int index = 0;
                        index < formats.length;
                        index++
                      ) ...<Widget>[
                        if (index > 0)
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.homeCardBorder,
                          ),
                        InkWell(
                          onTap: () =>
                              setSheetState(() => selected = formats[index]),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  selected == formats[index]
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  color: selected == formats[index]
                                      ? AppColors.confirmFill
                                      : const Color(0xFFD9CBB2),
                                  size: 26,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    formats[index],
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: selected == formats[index]
                                          ? AppColors.outlinedLabel
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      VisitActionButton(
                        label: l10n.exportAction,
                        onPressed: () =>
                            Navigator.of(sheetContext).pop(selected),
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
  );
}
