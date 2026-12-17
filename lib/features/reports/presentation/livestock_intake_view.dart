import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../domain/crop_geo.dart';
import '../domain/livestock_intake.dart';
import '../domain/livestock_search.dart';
import 'report_fields.dart';
import 'report_widgets.dart';

/// Livestock intake form shown after Edit loads the intake schema.
class LivestockIntakeView extends ConsumerStatefulWidget {
  const LivestockIntakeView({
    super.key,
    required this.form,
    required this.header,
    required this.farmerId,
  });

  final LivestockIntakeForm form;
  final List<Widget> header;
  final String farmerId;

  @override
  ConsumerState<LivestockIntakeView> createState() =>
      _LivestockIntakeViewState();
}

class _LivestockIntakeViewState extends ConsumerState<LivestockIntakeView> {
  final Map<String, TextEditingController> _fields =
      <String, TextEditingController>{};
  final Map<String, List<_AnimalRow>> _rows = <String, List<_AnimalRow>>{};
  final Set<String> _open = <String>{};
  int _tab = 0;
  String _openMenu = '';

  @override
  void initState() {
    super.initState();
    final Map<String, String> prefill = <String, String>{
      'farmer_id': widget.farmerId,
      ...ref.read(livestockPrefillProvider),
    };
    for (final LivestockIntakeTab tab in widget.form.tabs) {
      for (final LivestockIntakeSection section in tab.sections) {
        if (section.isList) {
          _rows[section.id] = <_AnimalRow>[];
          continue;
        }
        for (final LivestockIntakeField field in section.fields) {
          _seed(section.id, field, prefill);
        }
      }
    }
    _openFirst(0);
  }

  void _seed(
    String sectionId,
    LivestockIntakeField field,
    Map<String, String> prefill,
  ) {
    if (field.isGeo) {
      for (final String level in _levels) {
        _fields[_key(sectionId, level)] = TextEditingController(
          text: prefill[level] ?? '',
        );
      }
      return;
    }
    if (field.isPoint) {
      _fields[_key(sectionId, 'latitude')] = TextEditingController(
        text: prefill['latitude'] ?? '',
      );
      _fields[_key(sectionId, 'longitude')] = TextEditingController(
        text: prefill['longitude'] ?? '',
      );
      return;
    }
    final TextEditingController controller = TextEditingController(
      text: _initial(field, prefill[field.name] ?? ''),
    );
    _fields[_key(sectionId, field.name)] = controller;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final LivestockIntakeTab tab in widget.form.tabs) {
      for (final LivestockIntakeSection section in tab.sections) {
        if (section.isList) {
          continue;
        }
        for (final LivestockIntakeField field in section.fields) {
          if (!field.isAge) {
            continue;
          }
          final TextEditingController? age =
              _fields[_key(section.id, field.name)];
          if (age != null) {
            age.text = _ageFrom(section.id);
          }
        }
      }
    }
  }

  String _initial(LivestockIntakeField field, String raw) {
    if (raw.isEmpty) {
      return '';
    }
    for (final LivestockIntakeChoice choice in field.choices) {
      if (choice.id == raw || choice.label == raw) {
        return choice.label;
      }
    }
    return raw;
  }

  void _openFirst(int index) {
    final List<LivestockIntakeSection> sections =
        widget.form.tabs[index].sections;
    if (sections.isNotEmpty) {
      _open.add(sections.first.id);
    }
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _fields.values) {
      controller.dispose();
    }
    for (final List<_AnimalRow> rows in _rows.values) {
      for (final _AnimalRow row in rows) {
        row.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LivestockIntakeTab tab = widget.form.tabs[_tab];
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              ...widget.header,
              const SizedBox(height: 12),
              _Tabs(
                tabs: widget.form.tabs,
                selected: _tab,
                onTap: (int index) => setState(() {
                  _tab = index;
                  _openMenu = '';
                  _openFirst(index);
                }),
              ),
              const SizedBox(height: 12),
              for (final LivestockIntakeSection section
                  in tab.sections) ...<Widget>[
                _SectionCard(
                  title: section.title,
                  open: _open.contains(section.id),
                  onTap: () => setState(() {
                    if (!_open.add(section.id)) {
                      _open.remove(section.id);
                    }
                  }),
                  child: section.isList
                      ? _list(l10n, section)
                      : _fieldsOf(l10n, section, null),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        ReportStepFooter(
          onPrevious: _tab == 0
              ? null
              : () => setState(() {
                  _tab -= 1;
                  _openMenu = '';
                  _openFirst(_tab);
                }),
          onNext: _tab >= widget.form.tabs.length - 1
              ? null
              : () => setState(() {
                  _tab += 1;
                  _openMenu = '';
                  _openFirst(_tab);
                }),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations l10n, LivestockIntakeSection section) {
    final List<_AnimalRow> rows = _rows[section.id] ?? <_AnimalRow>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var index = 0; index < rows.length; index++) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.livestockAnimal(index + 1),
                  style: AppText.section,
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  rows.removeAt(index).dispose();
                }),
                child: Text(
                  l10n.livestockRemove,
                  style: AppText.listSubtitle.copyWith(
                    color: AppColors.priceDown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          _fieldsOf(l10n, section, rows[index]),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          onPressed: () => setState(() {
            rows.add(_AnimalRow(section));
          }),
          child: Text(
            '+ ${section.addLabel}',
            style: AppText.listSubtitle.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }

  Widget _fieldsOf(
    AppLocalizations l10n,
    LivestockIntakeSection section,
    _AnimalRow? row,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final LivestockIntakeField field in section.fields)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: field.isGeo
                ? _geo(l10n, section, field, row)
                : field.isPoint
                ? _point(l10n, section, row)
                : _one(l10n, section, field, row),
          ),
      ],
    );
  }

  Widget _geo(
    AppLocalizations l10n,
    LivestockIntakeSection section,
    LivestockIntakeField field,
    _AnimalRow? row,
  ) {
    final CropGeoLists lists = ref.watch(livestockGeoListsProvider);
    return Column(
      children: <Widget>[
        for (final String level in _levels)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _box(
              label: _levelLabel(l10n, level),
              required: field.required,
              controller: _controller(section.id, level, row),
              hint: l10n.livestockSelect(
                _levelLabel(l10n, level).toLowerCase(),
              ),
              menu: true,
              menuKey: _menuKey(section.id, level, row),
              options: _geoOptions(lists, level, section.id, row),
            ),
          ),
      ],
    );
  }

  Widget _point(
    AppLocalizations l10n,
    LivestockIntakeSection section,
    _AnimalRow? row,
  ) {
    return Column(
      children: <Widget>[
        _box(
          label: l10n.livestockHoldingLatitude,
          required: false,
          controller: _controller(section.id, 'latitude', row),
          hint: '0',
          number: true,
        ),
        const SizedBox(height: 16),
        _box(
          label: l10n.livestockHoldingLongitude,
          required: false,
          controller: _controller(section.id, 'longitude', row),
          hint: '0',
          number: true,
        ),
      ],
    );
  }

  Widget _one(
    AppLocalizations l10n,
    LivestockIntakeSection section,
    LivestockIntakeField field,
    _AnimalRow? row,
  ) {
    final TextEditingController controller = _controller(
      section.id,
      field.name,
      row,
    );
    return _box(
      label: field.label,
      required: field.required,
      controller: controller,
      hint: field.isAge
          ? ''
          : (field.placeholder.isEmpty ? '' : field.placeholder),
      locked: field.readOnly || field.isAge,
      menu: field.isSelect,
      menuKey: _menuKey(section.id, field.name, row),
      date: field.isDate,
      number: field.isNumber,
      options: field.choices.map((LivestockIntakeChoice c) => c.label).toList(),
      onChanged: field.name == 'date_of_birth'
          ? () => _refreshAge(section.id, row)
          : null,
    );
  }

  TextEditingController _controller(
    String sectionId,
    String name,
    _AnimalRow? row,
  ) {
    if (row != null) {
      return row.controller(name);
    }
    return _fields.putIfAbsent(
      _key(sectionId, name),
      TextEditingController.new,
    );
  }

  void _refreshAge(String sectionId, _AnimalRow? row) {
    final String age = _ageFrom(sectionId, row);
    for (final LivestockIntakeTab tab in widget.form.tabs) {
      for (final LivestockIntakeSection section in tab.sections) {
        if (section.id != sectionId) {
          continue;
        }
        for (final LivestockIntakeField field in section.fields) {
          if (field.isAge) {
            _controller(sectionId, field.name, row).text = age;
          }
        }
      }
    }
    setState(() {});
  }

  String _ageFrom(String sectionId, [_AnimalRow? row]) {
    final TextEditingController? dob = row == null
        ? _fields[_key(sectionId, 'date_of_birth')]
        : row.fields['date_of_birth'];
    if (dob == null) {
      return '';
    }
    final DateTime? date = _parseDate(dob.text);
    if (date == null) {
      return '';
    }
    final DateTime now = DateTime.now();
    int years = now.year - date.year;
    int months = now.month - date.month;
    if (now.day < date.day) {
      months -= 1;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    if (years < 0) {
      return '';
    }
    return AppLocalizations.of(context).livestockAge('$years', '$months');
  }

  List<String> _geoOptions(
    CropGeoLists lists,
    String level,
    String sectionId,
    _AnimalRow? row,
  ) {
    final List<CropGeoValue> source = switch (level) {
      'region' => lists.regions,
      'zone' => lists.zones,
      'woreda' => lists.woredas,
      _ => lists.kebeles,
    };
    final String current = _controller(sectionId, level, row).text;
    final List<String> names = source
        .map((CropGeoValue value) => value.name)
        .where((String name) => name.isNotEmpty)
        .toList();
    if (current.isNotEmpty && !names.contains(current)) {
      names.insert(0, current);
    }
    return names;
  }

  String _menuKey(String sectionId, String name, _AnimalRow? row) {
    return '$sectionId|$name|${row == null ? '' : identityHashCode(row)}';
  }

  Widget _box({
    required String label,
    required bool required,
    required TextEditingController controller,
    required String hint,
    bool locked = false,
    bool menu = false,
    String menuKey = '',
    bool date = false,
    bool number = false,
    List<String> options = const <String>[],
    VoidCallback? onChanged,
  }) {
    final bool filled = controller.text.trim().isNotEmpty;
    final bool prefilled = filled && _prefilled(controller);
    final bool readOnly = locked || prefilled;
    if (menu && !readOnly) {
      return ReportMenuField(
        label: label,
        hint: hint,
        required: required,
        value: controller.text,
        open: _openMenu == menuKey,
        options: <CropGeoValue>[
          for (final String option in options)
            CropGeoValue(id: option, name: option),
        ],
        selectedId: controller.text,
        onOpen: () => setState(() {
          _openMenu = _openMenu == menuKey ? '' : menuKey;
        }),
        onSelect: (String id) async {
          setState(() {
            controller.text = id;
            _openMenu = '';
            onChanged?.call();
          });
        },
      );
    }
    return ReportFieldLabel(
      label: label,
      required: required,
      auto: prefilled,
      child: ReportFieldBox(
        text: readOnly ? controller.text : '',
        controller: readOnly ? null : controller,
        hint: hint,
        menu: menu,
        muted: locked,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        icon: date ? Icons.calendar_today_outlined : null,
        iconAtEnd: true,
        onTap: !readOnly && date
            ? () => _pickDate(controller, onChanged)
            : null,
        onChanged: readOnly || date ? null : (_) => onChanged?.call(),
      ),
    );
  }

  bool _prefilled(TextEditingController controller) {
    final Map<String, String> saved = <String, String>{
      'farmer_id': widget.farmerId,
      ...ref.read(livestockPrefillProvider),
    };
    return saved.values.any((String value) => value == controller.text);
  }

  Future<void> _pickDate(
    TextEditingController controller,
    VoidCallback? onChanged,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _parseDate(controller.text) ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      controller.text = _formatDate(picked);
      onChanged?.call();
    });
  }
}

class _AnimalRow {
  _AnimalRow(LivestockIntakeSection section) {
    for (final LivestockIntakeField field in section.fields) {
      if (field.isGeo) {
        for (final String level in _levels) {
          fields[level] = TextEditingController();
        }
      } else if (field.isPoint) {
        fields['latitude'] = TextEditingController();
        fields['longitude'] = TextEditingController();
      } else {
        fields[field.name] = TextEditingController();
      }
    }
  }

  final Map<String, TextEditingController> fields =
      <String, TextEditingController>{};

  TextEditingController controller(String name) {
    return fields.putIfAbsent(name, TextEditingController.new);
  }

  void dispose() {
    for (final TextEditingController controller in fields.values) {
      controller.dispose();
    }
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.tabs,
    required this.selected,
    required this.onTap,
  });

  final List<LivestockIntakeTab> tabs;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final bool on = index == selected;
          final LivestockIntakeTab tab = tabs[index];
          return InkWell(
            onTap: () => onTap(index),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: on ? AppColors.primary : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      tab.label,
                      style: AppText.listSubtitle.copyWith(
                        color: on ? AppColors.primary : AppColors.body,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: on ? AppColors.primary : AppColors.statusFill,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          '${tab.fieldCount}',
                          style: AppText.meta.copyWith(
                            color: on ? AppColors.onFilled : AppColors.body,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.open,
    required this.onTap,
    required this.child,
  });

  final String title;
  final bool open;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: reportCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 48,
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(title, style: AppText.section)),
                    Icon(
                      open
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.body,
                    ),
                  ],
                ),
              ),
            ),
            if (open) child,
          ],
        ),
      ),
    );
  }
}

const List<String> _levels = <String>['region', 'zone', 'woreda', 'kebele'];

String _key(String sectionId, String name) => '$sectionId|$name';

String _levelLabel(AppLocalizations l10n, String level) {
  return switch (level) {
    'region' => l10n.livestockRegion,
    'zone' => l10n.livestockZone,
    'woreda' => l10n.livestockWoreda,
    _ => l10n.livestockKebele,
  };
}

DateTime? _parseDate(String raw) {
  final String text = raw.trim();
  final RegExpMatch? dmy = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$')
      .firstMatch(text);
  if (dmy != null) {
    return DateTime(
      int.parse(dmy.group(3)!),
      int.parse(dmy.group(2)!),
      int.parse(dmy.group(1)!),
    );
  }
  final RegExpMatch? ymd = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$')
      .firstMatch(text);
  if (ymd != null) {
    return DateTime(
      int.parse(ymd.group(1)!),
      int.parse(ymd.group(2)!),
      int.parse(ymd.group(3)!),
    );
  }
  return null;
}

String _formatDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(date.day)}-${two(date.month)}-${date.year}';
}
