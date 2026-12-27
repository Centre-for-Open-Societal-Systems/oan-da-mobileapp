import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_result.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';

/// One choice from `choices` or `options` on an intake field.
class IntakeChoice {
  const IntakeChoice({required this.id, required this.label});

  final String id;
  final String label;
}

/// A labeled field from a crop-sown intake section.
class IntakeField {
  const IntakeField({
    required this.name,
    required this.label,
    required this.dataType,
    required this.required,
    required this.readOnly,
    required this.choices,
  });

  final String name;
  final String label;
  final String dataType;
  final bool required;
  final bool readOnly;
  final List<IntakeChoice> choices;

  bool get chooses => !readOnly && choices.isNotEmpty;

  bool get picksDate => dataType == 'date' && !readOnly;

  String get shownLabel => required ? '$label*' : label;
}

/// One section of the intake form, with unlabeled system columns removed.
class IntakeSection {
  const IntakeSection({
    required this.id,
    required this.title,
    required this.isList,
    required this.fields,
  });

  final String id;
  final String title;
  final bool isList;
  final List<IntakeField> fields;
}

/// One crop sown intake form from `get_all_intake_forms`.
class CropSownForm {
  const CropSownForm({
    required this.formId,
    required this.mnemonic,
    required this.description,
    required this.registerId,
    required this.registerMnemonic,
  });

  final String formId;
  final String mnemonic;
  final String description;
  final String registerId;
  final String registerMnemonic;

  /// Label shown in the crop survey form menu.
  String get label => description.isNotEmpty ? description : mnemonic;

  /// `planning`, `cultivation`, `sowing`, or `harvesting`.
  String get stage {
    final String haystack = '$mnemonic $description'.toLowerCase();
    if (haystack.contains('planning')) {
      return 'planning';
    }
    if (haystack.contains('cultivation')) {
      return 'cultivation';
    }
    if (haystack.contains('harvest')) {
      return 'harvesting';
    }
    if (haystack.contains('sow')) {
      return 'sowing';
    }
    return '';
  }

  /// Crop edit tab for this form. Planning is 1, cultivation 2, sowing 3,
  /// harvesting 4. Unknown forms stay on Crop Sown.
  int get cropTab {
    return switch (stage) {
      'planning' => 1,
      'cultivation' => 2,
      'sowing' => 3,
      'harvesting' => 4,
      _ => 0,
    };
  }
}

List<CropSownForm> cropSownFormsFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is! List) {
    return const <CropSownForm>[];
  }
  final List<CropSownForm> forms = <CropSownForm>[];
  for (final Object? item in data) {
    if (item is! Map) {
      continue;
    }
    final Map<String, Object?> row = Map<String, Object?>.from(item);
    final String formId = _text(row['form_id']);
    if (formId.isEmpty) {
      continue;
    }
    forms.add(
      CropSownForm(
        formId: formId,
        mnemonic: _text(row['form_mnemonic']),
        description: _text(row['form_description']),
        registerId: _text(row['register_id']),
        registerMnemonic: _text(row['register_mnemonic']),
      ),
    );
  }
  return forms;
}

/// Planning (or another) crop-sown intake returned by the registry.
class CropIntakeForm {
  const CropIntakeForm({
    required this.formId,
    required this.mnemonic,
    required this.sections,
  });

  final String formId;
  final String mnemonic;
  final List<IntakeSection> sections;
}

/// Loaded when Submit crop report opens. Offline and failed calls stay null
/// so the sample planning form remains available.
final cropPlanningIntakeProvider = FutureProvider<CropIntakeForm?>((Ref ref) {
  return ref.watch(cropStageIntakeProvider('planning').future);
});

/// Intake schema for planning, cultivation, sowing, or harvesting.
final cropStageIntakeProvider = FutureProvider.family<CropIntakeForm?, String>((
  Ref ref,
  String form,
) async {
  if (!await ref.watch(connectivityPortProvider).isOnline) {
    return null;
  }
  try {
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .cropIntakeForm(form: form);
    final Map<String, Object?>? json = result.json;
    if (!result.ok || json == null) {
      return null;
    }
    final CropIntakeForm parsed = cropIntakeFromResponse(json);
    if (parsed.sections.isEmpty) {
      return null;
    }
    return parsed;
  } on Object {
    return null;
  }
});

CropIntakeForm cropIntakeFromResponse(Map<String, Object?> json) {
  final Object? data = json['data'];
  final Map<String, Object?> body = data is Map
      ? Map<String, Object?>.from(data)
      : json;
  final List<IntakeSection> sections = <IntakeSection>[];
  final Object? rawSections = body['sections'];
  if (rawSections is List) {
    for (final Object? item in rawSections) {
      if (item is! Map) {
        continue;
      }
      final Map<String, Object?> section = Map<String, Object?>.from(item);
      final List<IntakeField> fields = _fields(section['fields']);
      if (fields.isEmpty) {
        continue;
      }
      final String mnemonic = _text(section['section_mnemonic']);
      sections.add(
        IntakeSection(
          id: _text(section['section_id']).isEmpty
              ? mnemonic
              : _text(section['section_id']),
          title: _sectionTitle(mnemonic),
          isList: section['is_list'] == true,
          fields: fields,
        ),
      );
    }
  }
  return CropIntakeForm(
    formId: _text(body['form_id']),
    mnemonic: _text(body['form_mnemonic']),
    sections: sections,
  );
}

List<IntakeField> _fields(Object? raw) {
  if (raw is! List) {
    return const <IntakeField>[];
  }
  final List<IntakeField> fields = <IntakeField>[];
  for (final Object? item in raw) {
    if (item is! Map) {
      continue;
    }
    final Map<String, Object?> field = Map<String, Object?>.from(item);
    final String label = _text(field['label']);
    final String type = _text(field['data_type']);
    if (label.isEmpty || type == 'json') {
      continue;
    }
    fields.add(
      IntakeField(
        name: _text(field['field_name']),
        label: label,
        dataType: type,
        required: field['required'] == true,
        readOnly: field['readonly'] == true,
        choices: _choices(field),
      ),
    );
  }
  return fields;
}

List<IntakeChoice> _choices(Map<String, Object?> field) {
  final List<IntakeChoice> choices = <IntakeChoice>[];
  final Object? catalog = field['choices'];
  if (catalog is List) {
    for (final Object? item in catalog) {
      if (item is! Map) {
        continue;
      }
      final Map<String, Object?> choice = Map<String, Object?>.from(item);
      final String label = _text(choice['value_display']);
      final String id = _text(choice['value_id']);
      if (label.isEmpty || id.isEmpty) {
        continue;
      }
      choices.add(IntakeChoice(id: id, label: label));
    }
  }
  if (choices.isNotEmpty) {
    return choices;
  }
  final Object? options = field['options'];
  if (options is! List) {
    return choices;
  }
  for (final Object? item in options) {
    if (item is! Map) {
      continue;
    }
    final Map<String, Object?> option = Map<String, Object?>.from(item);
    final String label = _text(option['label']);
    final String id = _text(option['value']);
    if (label.isEmpty || id.isEmpty) {
      continue;
    }
    choices.add(IntakeChoice(id: id, label: label));
  }
  return choices;
}

String _sectionTitle(String mnemonic) {
  String text = mnemonic;
  if (text.startsWith('cs_')) {
    text = text.substring(3);
  }
  final List<String> words = text
      .split('_')
      .where((String word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) {
    return mnemonic;
  }
  return words
      .map(
        (String word) =>
            '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}

String _text(Object? value) {
  if (value == null) {
    return '';
  }
  return value.toString().trim();
}
