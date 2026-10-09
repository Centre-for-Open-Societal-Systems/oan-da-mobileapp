import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/sync/workmanager_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await registerSyncCallback();
  runApp(const ProviderScope(child: OpenAgriApp()));
}