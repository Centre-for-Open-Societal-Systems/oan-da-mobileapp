import 'package:flutter/foundation.dart';

import 'grievance_web_rules.dart';

/// One level of the area picker as it should be shown.
class GrievanceAreaField {
  const GrievanceAreaField({
    required this.level,
    required this.locked,
    required this.code,
    required this.name,
    required this.options,
    required this.parentChosen,
    this.resolving = false,
  });

  final String level;

  /// Fixed by the account, so there is nothing to choose.
  final bool locked;

  /// The account's area is still being looked up.
  final bool resolving;
  final String code;
  final String name;

  /// Null while they load or while the parent is not chosen.
  final List<GrievanceArea>? options;
  final bool parentChosen;
}

/// Region to kebele picker. Levels known from the account are locked, and the
/// others are chosen from the registry's list for their parent.
class GrievanceAreaController extends ChangeNotifier {
  GrievanceAreaController(this._load);

  /// Areas of [level] under [parent], or null when they could not be loaded.
  final Future<List<GrievanceArea>?> Function(String level, String parent)
  _load;

  Map<String, GrievanceArea> _preset = const <String, GrievanceArea>{};
  final Map<String, String> _chosen = <String, String>{};
  final Map<String, List<GrievanceArea>> _areas =
      <String, List<GrievanceArea>>{};
  final Set<String> _loading = <String>{};
  final Set<String> _failed = <String>{};
  bool _started = false;
  bool _disposed = false;

  void start(Map<String, GrievanceArea> preset) {
    _preset = preset;
    _started = true;
    _refresh();
  }

  void choose(String level, String code) {
    final int index = grievanceAreaLevels.indexOf(level);
    _chosen[level] = code;
    grievanceAreaLevels.skip(index + 1).forEach(_chosen.remove);
    _refresh();
  }

  void reset() {
    _chosen.clear();
    _refresh();
  }

  /// Tries again after a failed load.
  void retry() {
    if (_failed.isNotEmpty) {
      _failed.clear();
      _refresh();
    }
  }

  bool get failed => _failed.isNotEmpty;

  /// The kebele to submit, once it is known.
  GrievanceArea? get kebele {
    final GrievanceAreaField field = fields.last;
    if (field.resolving || field.code.isEmpty) {
      return null;
    }
    return GrievanceArea(
      code: field.code,
      name: grievanceAreaIsCode(field.name) ? '' : field.name,
    );
  }

  List<GrievanceAreaField> get fields {
    final List<GrievanceAreaField> found = <GrievanceAreaField>[];
    for (final String level in grievanceAreaLevels) {
      final GrievanceAreaField? parent = found.isEmpty ? null : found.last;
      found.add(_field(level, parent));
    }
    return found;
  }

  /// Parent whose list holds [level]: the account's own area first, then the
  /// area chosen above it.
  String? _parentOf(String level, GrievanceAreaField? parent) {
    if (parent == null) {
      return 'ET';
    }
    final String own = grievanceAreaCodeAt(
      _preset[level]?.code ?? '',
      parent.level,
    );
    if (own.isNotEmpty) {
      return own;
    }
    return parent.code.isEmpty || parent.resolving ? null : parent.code;
  }

  GrievanceAreaField _field(String level, GrievanceAreaField? parent) {
    final String? from = _parentOf(level, parent);
    final String key = '$level:$from';
    final bool failed = _failed.contains(key);
    final List<GrievanceArea>? areas = failed
        ? const <GrievanceArea>[]
        : _areas[key];
    final bool parentChosen = parent == null || parent.code.isNotEmpty;
    final GrievanceArea? own = _preset[level];
    if (own != null && from != null) {
      if (areas == null || (failed && own.code.isNotEmpty)) {
        return GrievanceAreaField(
          level: level,
          locked: true,
          resolving: !failed,
          code: own.code,
          name: own.name,
          options: null,
          parentChosen: parentChosen,
        );
      }
      final GrievanceArea? match = _match(areas, own);
      if (match != null) {
        return GrievanceAreaField(
          level: level,
          locked: true,
          code: match.code,
          name: match.name,
          options: null,
          parentChosen: parentChosen,
        );
      }
    }
    final String code = _chosen[level] ?? '';
    return GrievanceAreaField(
      level: level,
      locked: false,
      code: code,
      name:
          areas
              ?.where((GrievanceArea area) => area.code == code)
              .map((GrievanceArea area) => area.name)
              .firstOrNull ??
          '',
      options: areas,
      parentChosen: parentChosen,
    );
  }

  GrievanceArea? _match(List<GrievanceArea> areas, GrievanceArea own) {
    final String name = own.name.toLowerCase();
    final String id = own.id.isNotEmpty ? own.id : own.name;
    return areas
            .where(
              (GrievanceArea area) =>
                  own.code.isNotEmpty && area.code == own.code,
            )
            .firstOrNull ??
        areas
            .where(
              (GrievanceArea area) =>
                  id.isNotEmpty && (area.id == id || area.code == id),
            )
            .firstOrNull ??
        areas
            .where(
              (GrievanceArea area) =>
                  name.isNotEmpty && area.name.trim().toLowerCase() == name,
            )
            .firstOrNull;
  }

  void _refresh() {
    if (_disposed) {
      return;
    }
    if (_started) {
      GrievanceAreaField? parent;
      for (final String level in grievanceAreaLevels) {
        final String? from = _parentOf(level, parent);
        if (from != null) {
          _fetch(level, from);
        }
        parent = _field(level, parent);
      }
    }
    notifyListeners();
  }

  Future<void> _fetch(String level, String parent) async {
    final String key = '$level:$parent';
    if (_areas.containsKey(key) ||
        _failed.contains(key) ||
        !_loading.add(key)) {
      return;
    }
    List<GrievanceArea>? areas;
    try {
      areas = await _load(level, parent);
    } on Object {
      areas = null;
    }
    _loading.remove(key);
    if (areas == null) {
      _failed.add(key);
    } else {
      _areas[key] = areas;
    }
    _refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
