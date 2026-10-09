import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// One market price row. [positive] paints the change green; a drop uses red.
class PriceQuote {
  const PriceQuote({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.unit,
    required this.change,
    required this.positive,
  });

  final String title;
  final String subtitle;
  final String amount;
  final String unit;
  final String change;
  final bool positive;
}

class PriceTile extends StatelessWidget {
  const PriceTile({super.key, required this.quote});

  final PriceQuote quote;

  @override
  Widget build(BuildContext context) {
    final Color changeColor = quote.positive
        ? AppColors.primary
        : AppColors.priceDown;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(quote.title, style: AppText.listTitle),
                  const SizedBox(height: 2),
                  Text(quote.subtitle, style: AppText.listSubtitle),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(quote.amount, style: AppText.price),
                    const SizedBox(width: 4),
                    Text(quote.unit, style: AppText.priceUnit),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  quote.change,
                  style: AppText.priceChange.copyWith(color: changeColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
