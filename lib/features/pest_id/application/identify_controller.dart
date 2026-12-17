import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/pest_classifier_service.dart';

/// Holds the photo and the on-device match for the capture flow.
class IdentifyState {
  const IdentifyState({this.bytes, this.prediction});

  final Uint8List? bytes;
  final PestPrediction? prediction;
}

class IdentifyController extends Notifier<IdentifyState> {
  @override
  IdentifyState build() => const IdentifyState();

  void clear() {
    state = const IdentifyState();
  }

  /// Matches [bytes] on this device. Empty bytes stay a 0% match.
  PestPrediction submit(Uint8List bytes) {
    final PestPrediction prediction = OnDevicePestModel.identify(bytes);
    state = IdentifyState(bytes: bytes, prediction: prediction);
    return prediction;
  }
}
