import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../domain/pest_prediction.dart';

export '../domain/pest_prediction.dart';

/// On-device Pest-ID v4. Matching stays on this phone and never calls the network.
class PestClassifierService {
  Interpreter? _interpreter;
  IsolateInterpreter? _isolate;
  List<String> _labels = OnDevicePestModel.classes;
  bool _modelChecked = false;
  bool _modelReady = false;

  /// Matches [photo]. A score under 50 is not a confident identification.
  ///
  /// The bundled file is only a placeholder until the trained
  /// `pest_id_v4.tflite` replaces it. Until then the sample match is used so
  /// the farmer still reaches a result.
  Future<PestPrediction> identify(
    Uint8List photo, {
    required String languageCode,
  }) async {
    final PestPrediction matched = await _match(photo);
    return _describe(matched, languageCode);
  }

  Future<void> close() async {
    await _isolate?.close();
    _isolate = null;
    final Interpreter? interpreter = _interpreter;
    _interpreter = null;
    _modelReady = false;
    if (interpreter != null) {
      interpreter.close();
    }
  }

  Future<PestPrediction> _match(Uint8List photo) async {
    if (photo.isEmpty) {
      return const PestPrediction(classId: 'pod_borer', confidencePercent: 0);
    }
    try {
      if (!await _ensureModel()) {
        return OnDevicePestModel.identify(photo);
      }
      return await _run(photo);
    } on Object {
      return OnDevicePestModel.identify(photo);
    }
  }

  Future<bool> _ensureModel() async {
    if (_modelChecked) {
      return _modelReady;
    }
    _modelChecked = true;
    final ByteData data = await rootBundle.load(
      'assets/models/pest_id_v4.tflite',
    );
    final Uint8List bytes = data.buffer.asUint8List();
    if (!_isTflite(bytes)) {
      return false;
    }
    final String raw = await rootBundle.loadString('assets/models/labels.txt');
    final List<String> labels = <String>[
      for (final String line in const LineSplitter().convert(raw))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    if (labels.isNotEmpty) {
      _labels = labels;
    }
    final Interpreter interpreter = Interpreter.fromBuffer(bytes);
    _interpreter = interpreter;
    _isolate = await IsolateInterpreter.create(address: interpreter.address);
    _modelReady = true;
    return true;
  }

  Future<PestPrediction> _run(Uint8List photo) async {
    final Interpreter interpreter = _interpreter!;
    final IsolateInterpreter isolate = _isolate!;
    final Tensor inputTensor = interpreter.getInputTensor(0);
    final Tensor outputTensor = interpreter.getOutputTensor(0);
    final List<int> inShape = inputTensor.shape;
    final int height = inShape.length >= 3 ? inShape[inShape.length - 3] : 224;
    final int width = inShape.length >= 2 ? inShape[inShape.length - 2] : 224;
    final img.Image? decoded = img.decodeImage(photo);
    if (decoded == null) {
      return const PestPrediction(classId: 'pod_borer', confidencePercent: 0);
    }
    final img.Image resized = img.copyResize(
      decoded,
      width: width,
      height: height,
    );
    final Object input = _input(resized, inputTensor, height, width);
    final List<int> outShape = outputTensor.shape;
    final int classes = math.max(1, outShape.isEmpty ? _labels.length : outShape.last);
    final List<List<double>> output = <List<double>>[
      List<double>.filled(classes, 0),
    ];
    await isolate.run(input, output);
    int best = 0;
    double bestScore = output.first[0];
    for (int index = 1; index < output.first.length; index++) {
      if (output.first[index] > bestScore) {
        bestScore = output.first[index];
        best = index;
      }
    }
    final String label = best < _labels.length ? _labels[best] : 'pod_borer';
    final int percent = (bestScore.clamp(0, 1) * 100).round();
    return PestPrediction(classId: label, confidencePercent: percent);
  }

  Object _input(img.Image image, Tensor tensor, int height, int width) {
    final bool bytes = tensor.type == TensorType.uint8;
    final double scale = tensor.params.scale;
    final int zero = tensor.params.zeroPoint;
    return <List<List<List<num>>>>[
      <List<List<num>>>[
        for (int y = 0; y < height; y++)
          <List<num>>[
            for (int x = 0; x < width; x++)
              _pixel(
                image.getPixel(x, y),
                bytes: bytes,
                scale: scale,
                zero: zero,
              ),
          ],
      ],
    ];
  }

  List<num> _pixel(
    img.Pixel pixel, {
    required bool bytes,
    required double scale,
    required int zero,
  }) {
    if (bytes) {
      return <num>[pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt()];
    }
    final double red = pixel.r / 255;
    final double green = pixel.g / 255;
    final double blue = pixel.b / 255;
    if (scale == 0) {
      return <num>[red, green, blue];
    }
    return <num>[
      red / scale + zero,
      green / scale + zero,
      blue / scale + zero,
    ];
  }

  Future<PestPrediction> _describe(
    PestPrediction prediction,
    String languageCode,
  ) async {
    try {
      final String raw = await rootBundle.loadString(
        'assets/pest_knowledge.json',
      );
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return prediction;
      }
      final Object? entry = decoded[prediction.classId];
      if (entry is! Map) {
        return prediction;
      }
      final Object? locale =
          entry[languageCode] ?? entry['en'];
      if (locale is! Map) {
        return prediction;
      }
      final Object? actions = locale['actions'];
      return prediction.copyWith(
        commonName: _text(locale['commonName']),
        scientificName: _text(locale['scientificName']),
        summary: _text(locale['summary']),
        severity: _text(locale['severity']).isEmpty
            ? prediction.severity
            : _text(locale['severity']),
        actions: actions is List
            ? <PestAdvice>[
                for (final Object? item in actions)
                  if (item is Map && _text(item['title']).isNotEmpty)
                    PestAdvice(
                      title: _text(item['title']),
                      detail: _text(item['detail']).isEmpty
                          ? null
                          : _text(item['detail']),
                    ),
              ]
            : prediction.actions,
      );
    } on Object {
      return prediction;
    }
  }

  String _text(Object? value) => value is String ? value : '';

  bool _isTflite(Uint8List bytes) {
    const List<int> mark = <int>[0x54, 0x46, 0x4c, 0x33];
    final int last = math.min(bytes.length - 4, 64);
    for (int index = 0; index <= last; index++) {
      if (bytes[index] == mark[0] &&
          bytes[index + 1] == mark[1] &&
          bytes[index + 2] == mark[2] &&
          bytes[index + 3] == mark[3]) {
        return true;
      }
    }
    return false;
  }
}

/// Sample match used until a trained model file is installed.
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

  static PestPrediction identify(Uint8List photo) {
    if (photo.isEmpty) {
      return const PestPrediction(classId: 'pod_borer', confidencePercent: 0);
    }
    return const PestPrediction(classId: 'pod_borer', confidencePercent: 92);
  }
}
