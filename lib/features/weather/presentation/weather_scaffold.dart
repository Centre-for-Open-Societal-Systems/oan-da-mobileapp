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

  /// Kept so existing screens still compile. Every titled screen uses the
  /// white bar.
  final bool light;

  /// Page fill. Screens that omit this use the shared page color.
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
            ScreenAppBar(title: title, spoken: spoken),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
