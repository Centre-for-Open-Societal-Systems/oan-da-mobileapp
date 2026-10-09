import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'accessible_tap_target.dart';

/// A question row that expands to show its answer and collapses again.
class FaqQuestionTile extends StatelessWidget {
  const FaqQuestionTile({
    super.key,
    required this.question,
    required this.category,
    required this.answer,
    required this.expanded,
    required this.onToggle,
    this.onOpen,
  });

  final String question;
  final String category;
  final String answer;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            button: true,
            expanded: expanded,
            label: question,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: <Widget>[
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.greenBackground,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: SizedBox.square(
                      dimension: 40,
                      child: Icon(
                        Icons.help_outline,
                        color: AppColors.toggleOnEnd,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onOpen ?? onToggle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            question,
                            maxLines: expanded ? 3 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(category, style: AppText.listSubtitle),
                        ],
                      ),
                    ),
                  ),
                  AccessibleTapTarget(
                    semanticLabel: question,
                    onTap: onToggle,
                    child: Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                answer,
                style: AppText.listSubtitle.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
