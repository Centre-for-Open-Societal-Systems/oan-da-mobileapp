import 'package:flutter/material.dart';

/// Dims the page and shows a spinner while a request is in flight.
class BusyOverlay extends StatelessWidget {
  const BusyOverlay({super.key, required this.busy, required this.child});

  final bool busy;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        child,
        if (busy) ...<Widget>[
          const ModalBarrier(dismissible: false, color: Color(0x33000000)),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}
