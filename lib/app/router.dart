import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/session_expired_dialog.dart';
import '../features/onboarding/presentation/onboarding_page.dart';

/// Root navigator. Feature screens pushed with [Navigator] stay on this stack.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    navigatorKey: SessionPrompt.navigatorKey,
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          return const AppStart();
        },
      ),
    ],
  );
});
