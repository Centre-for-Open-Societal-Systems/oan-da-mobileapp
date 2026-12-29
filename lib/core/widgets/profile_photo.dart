import 'package:flutter/material.dart';

import '../network/client_header.dart';

/// Round profile photo. Shows [fallback] when there is no photo, while it
/// loads, and when it cannot be loaded.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({
    super.key,
    required this.url,
    required this.size,
    required this.fallback,
    this.imageKey,
  });

  final String url;
  final double size;
  final Widget fallback;
  final Key? imageKey;

  @override
  Widget build(BuildContext context) {
    final String source = url.trim();
    final Widget placeholder = Center(child: fallback);
    if (source.isEmpty) {
      return SizedBox.square(dimension: size, child: placeholder);
    }
    return SizedBox.square(
      dimension: size,
      child: Image.network(
        source,
        headers: ClientHeader.forUrl(source),
        key: imageKey,
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        frameBuilder:
            (
              BuildContext context,
              Widget child,
              int? frame,
              bool wasSynchronouslyLoaded,
            ) {
              if (frame == null && !wasSynchronouslyLoaded) {
                return placeholder;
              }
              return ClipOval(child: child);
            },
        errorBuilder: (BuildContext context, Object _, StackTrace? _) =>
            placeholder,
      ),
    );
  }
}
