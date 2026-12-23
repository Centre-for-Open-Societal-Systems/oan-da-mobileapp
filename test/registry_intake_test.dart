import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/features/reports/domain/registry_intake.dart';

void main() {
  test('registry intake keeps section order, labels, and dropdown sources', () {
    final RegistryIntakeForm?
    form = registryIntakeFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'form_id': '6be15ab9-0f1b-4c38-995f-395d52a1b17a',
        'form_name': 'cropsown',
        'register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
        'intake_form': <String, Object?>{
          'form_description': 'Cultivation intake form',
          'tabs': <Object?>[
            <String, Object?>{
              'sections': <Object?>[
                <String, Object?>{
                  'section_id': 'cropsown_cultivation_details_section_01',
                  'section_order': 3,
                  'section_register_id': 'c9ee1d48-93b5-52d5-a8fc-280266a39c10',
                  'is_list': true,
                  'section_ui_schema': <String, Object?>{
                    'section-title': 'Cultivation / Land Preparation Details',
                    'panels': <Object?>[
                      <String, Object?>{
                        'widgets': <Object?>[
                          <String, Object?>{
                            'widget': 'dialog-table',
                            'widget-data-columns': <Object?>[
                              <String, Object?>{
                                'column-key': 'land_id',
                                'widget': 'text',
                                'widget-label': 'Land ID',
                                'widget-required': true,
                              },
                              <String, Object?>{
                                'column-key': 'commodity',
                                'widget': 'select',
                                'widget-label': 'Crop',
                                'widget-data-options': <String, Object?>{
                                  'action': 'require',
                                  'condition': <String, Object?>{
                                    'field': 'is_planning_record_created',
                                    'operator': 'equals',
                                    'value': false,
                                  },
                                },
                              },
                              <String, Object?>{
                                'column-key': 'plot_category',
                                'widget': 'select',
                                'widget-label': 'Plot Category',
                                'widget-data-options': <String, Object?>{
                                  'action': 'show',
                                  'condition': <String, Object?>{
                                    'field': 'is_planning_record_created',
                                    'operator': 'equals',
                                    'value': false,
                                  },
                                },
                                'widget-data-source': <String, Object?>{
                                  'type': 'api',
                                  'params': <String, Object?>{
                                    'attribute_id': 'PLOT_CATEGORY',
                                    'data_type': 'attribute',
                                  },
                                },
                              },
                              <String, Object?>{
                                'column-key': 'map_location',
                                'widget': 'oan-geo-point',
                                'widget-label': 'Map location',
                              },
                            ],
                          },
                        ],
                      },
                    ],
                  },
                },
                <String, Object?>{
                  'section_id': 'crop_farmer_lookup',
                  'section_order': 1,
                  'section_register_id': '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
                  'is_list': false,
                  'section_ui_schema': <String, Object?>{
                    'section-title': 'Farmer lookup',
                    'panels': <Object?>[
                      <String, Object?>{
                        'widgets': <Object?>[
                          <String, Object?>{
                            'widget': 'text',
                            'widget-id': 'farmer_id',
                            'widget-label': 'Farmer ID',
                            'widget-required': true,
                          },
                        ],
                      },
                    ],
                  },
                },
              ],
            },
          ],
        },
      },
    });

    expect(form, isNotNull);
    expect(form!.description, 'Cultivation intake form');
    expect(
      form.sections.map((RegistryIntakeSection section) => section.title),
      <String>['Farmer lookup', 'Cultivation / Land Preparation Details'],
    );
    final RegistryIntakeSection cultivation = form.sections.last;
    expect(cultivation.isList, isTrue);
    expect(
      cultivation.fields.map((RegistryIntakeField field) => field.label),
      <String>['Land ID', 'Crop', 'Plot Category'],
    );
    expect(cultivation.fields[1].requiredIn(const <String, Object?>{}), isTrue);
    expect(
      cultivation.fields[1].requiredIn(<String, Object?>{
        'is_planning_record_created': 'true',
      }),
      isFalse,
    );
    expect(
      cultivation.fields[1].requiredIn(<String, Object?>{
        'is_planning_record_created': 'false',
      }),
      isTrue,
    );
    expect(cultivation.fields.last.source?.fieldName, 'PLOT_CATEGORY');
    expect(
      cultivation.fields.last.visibleIn(const <String, Object?>{}),
      isTrue,
    );
    expect(
      cultivation.fields.last.visibleIn(<String, Object?>{
        'is_planning_record_created': 'true',
      }),
      isFalse,
    );
    expect(
      cultivation.fields.last.visibleIn(<String, Object?>{
        'is_planning_record_created': 'false',
      }),
      isTrue,
    );
  });

  test('registry save reads submission and internal record ids', () {
    final RegistryIntakeSave saved = registryIntakeSaveFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'submission_id': '8ea0ffe7-e368-4045-910c-e48c222b66e9',
          'section_payloads': <Object?>[
            <String, Object?>{
              'is_list': false,
              'records': <Object?>[
                <String, Object?>{
                  'farmer_id': 'FR-9216058798',
                  'internal_record_id': 'c2645851-19ef-49ad-8f50-54ede7458880',
                },
              ],
            },
            <String, Object?>{
              'is_list': true,
              'records': <Object?>[
                <String, Object?>{
                  'internal_record_id': '9860bd45-1831-4c79-a703-4349cf5b52cf',
                  'link_internal_record_id':
                      'c2645851-19ef-49ad-8f50-54ede7458880',
                },
              ],
            },
          ],
        },
      },
    );
    expect(saved.submissionId, '8ea0ffe7-e368-4045-910c-e48c222b66e9');
    expect(saved.internalRecordId, 'c2645851-19ef-49ad-8f50-54ede7458880');
  });
}
