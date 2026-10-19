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
  });

  final String title;
  final Widget body;
  final String? spoken;

  /// Detail and alerts use a light bar. The forecast list and city picker
  /// keep the green bar.
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            ScreenAppBar(
              title: title,
              spoken: spoken,
              backgroundColor: light
                  ? pageBackground(context)
                  : AppColors.primary,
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
