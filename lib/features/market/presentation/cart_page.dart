import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/menu_row.dart';
import '../application/market_cart.dart';
import '../data/market_catalog.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<CartLine> lines = ref.watch(marketCartProvider);
    final int total = lines.fold<int>(0, (int sum, CartLine line) {
      return sum + line.total;
    });

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.cart),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                if (lines.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: EmptyState(
                      icon: Icons.shopping_cart_outlined,
                      title: l10n.cartEmptyTitle,
                      message: l10n.cartEmptyMessage,
                    ),
                  )
                else
                  for (
                    int index = 0;
                    index < lines.length;
                    index++
                  ) ...<Widget>[
                    MenuRow(
                      icon: Icons.shopping_cart_outlined,
                      label: lines[index].title,
                      subtitle: l10n.cartLineDetail(
                        lines[index].quantity,
                        formatGrouped(lines[index].unitPrice),
                      ),
                      showChevron: false,
                      trailing: _Quantity(
                        amount: formatGrouped(lines[index].total),
                        quantity: lines[index].quantity,
                        onChanged: (int quantity) {
                          ref
                              .read(marketCartProvider.notifier)
                              .setQuantity(index, quantity);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(l10n.totalLabel, style: AppText.section),
                    ),
                    Text(
                      l10n.totalWithUnit(formatGrouped(total)),
                      style: AppText.section,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: l10n.checkout,
                  trailing: Icons.shopping_bag_outlined,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.savedToHistory)),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Quantity extends StatelessWidget {
  const _Quantity({
    required this.amount,
    required this.quantity,
    required this.onChanged,
  });

  final String amount;
  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(amount, style: AppText.listTitle),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Step(
              icon: Icons.remove,
              label: '-',
              onTap: quantity > 1 ? () => onChanged(quantity - 1) : null,
            ),
            SizedBox(
              width: 24,
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                style: AppText.listTitle,
              ),
            ),
            _Step(
              icon: Icons.add,
              label: '+',
              onTap: () => onChanged(quantity + 1),
            ),
          ],
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AccessibleTapTarget(
      semanticLabel: label,
      onTap: onTap,
      child: Icon(
        icon,
        size: 16,
        color: onTap == null ? AppColors.toggleOff : AppColors.primary,
      ),
    );
  }
}
