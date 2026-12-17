import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Green weather summary. One gradient layer, no shadow.
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.city,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.rain,
    this.onTap,
  });

  final String city;
  final String temperature;
  final String condition;
  final String humidity;
  final String rain;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: city,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: RepaintBoundary(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: AppColors.greenSurfaceGradient,
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.location_on,
                                  color: AppColors.onFilled,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  city,
                                  style: AppText.onGreen.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              temperature,
                              style: AppText.onGreen.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                            ),
                            Text(condition, style: AppText.onGreen),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.wb_sunny_outlined,
                        color: AppColors.onFilled,
                        size: 40,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$humidity    $rain',
                  style: AppText.listSubtitle.copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
