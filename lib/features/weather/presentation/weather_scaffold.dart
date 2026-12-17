import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/screen_app_bar.dart';

/// Page shell for a titled screen. The home screen does not use this.
class WeatherScaffold extends StatelessWidget {
  const WeatherScaffold({
    super.key,
    required this.title,
    required this.body,
    this.spoken,
    this.light = false,
    this.backgroundColor,
  });

  final String title;
  final Widget body;
  final String? spoken;

  /// Detail, alerts, and the city picker use a light bar. The forecast
  /// list keeps the green bar.
  final bool light;

  /// Page fill. The city picker passes white; other screens use the page color.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final Color page = backgroundColor ?? pageBackground(context);
    return Scaffold(
      backgroundColor: page,
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            ScreenAppBar(
              title: title,
              spoken: spoken,
              backgroundColor: light ? page : AppColors.primary,
              foregroundColor: light ? AppTone.ink : AppColors.onFilled,
              readScreenColor: light ? AppColors.primary : AppColors.onFilled,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
