import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/sync/workmanager_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Default image cache is 100 MB. Keep it small for 1–2 GB phones.
  final ImageCache images = PaintingBinding.instance.imageCache;
  images.maximumSize = 32;
  images.maximumSizeBytes = 16 * 1024 * 1024;
  await registerSyncCallback();
  runApp(const ProviderScope(child: OpenAgriApp()));
}