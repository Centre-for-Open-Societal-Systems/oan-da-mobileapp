import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// One home-screen service. Reused anywhere a labeled icon action is needed.
class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.icon,
    required this.label,
  });

  final String id;
  final IconData icon;
  final String label;
}

/// Four-column service grid. Rows are plain widgets, not a nested scroll view.
class ServiceGrid extends StatelessWidget {
  const ServiceGrid({
    super.key,
    required this.items,
    this.onTap,
    this.columns = 4,
  });

  final List<ServiceItem> items;
  final ValueChanged<int>? onTap;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < items.length; start += columns) {
      final int end = start + columns > items.length
          ? items.length
          : start + columns;
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: start == 0 ? 0 : 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int index = start; index < end; index++)
                Expanded(
                  child: ServiceTile(
                    item: items[index],
                    onTap: onTap == null ? null : () => onTap!(index),
                  ),
                ),
              for (int pad = end - start; pad < columns; pad++)
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({super.key, required this.item, this.onTap});

  final ServiceItem item;
  final VoidCallback? onTap;

  static const double iconBox = 56;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.greenBackground,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: SizedBox(
                width: iconBox,
                height: iconBox,
                child: Icon(item.icon, color: AppColors.toggleOnEnd, size: 26),
              ),
            ),
            const SizedBox(height: 8),
            ExcludeSemantics(
              child: Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.serviceLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
