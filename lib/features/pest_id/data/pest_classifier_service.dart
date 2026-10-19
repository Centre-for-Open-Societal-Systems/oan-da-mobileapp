import 'dart:typed_data';

import '../domain/pest_prediction.dart';

export '../domain/pest_prediction.dart';

/// On-device Pest-ID v4. Matching stays in memory and never calls the network.
///
/// The current match is the bundled stub. A TFLite interpreter will replace
/// [identify] and run off the main isolate.
abstract final class OnDevicePestModel {
  static const List<String> classes = <String>[
    'pod_borer',
    'fall_armyworm',
    'african_armyworm',
    'stalk_borer',
    'shoot_fly',
    'aphid',
    'whitefly',
    'thrips',
    'leaf_miner',
    'cutworm',
    'pink_bollworm',
    'bean_fly',
    'rust',
    'leaf_blight',
    'powdery_mildew',
    'anthracnose',
    'bacterial_blight',
    'root_rot',
  ];

  /// Matches the posted photo on this device. No network call.
  static PestPrediction identify(Uint8List photo) {
    if (photo.isEmpty) {
      return const PestPrediction(classId: 'pod_borer', confidencePercent: 0);
    }
    return const PestPrediction(classId: 'pod_borer', confidencePercent: 92);
  }
}
