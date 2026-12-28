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

  test('crop forms hide the crop location tab when other steps remain', () {
    final RegistryIntakeForm? form = registryIntakeFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'form_id': 'form-1',
          'form_name': 'cropsown',
          'intake_form': <String, Object?>{
            'tabs': <Object?>[
              <String, Object?>{
                'sections': <Object?>[
                  <String, Object?>{
                    'section_id': 'crop_farmer_lookup',
                    'section_order': 1,
                    'section_register_id': 'register-1',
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
                            },
                          ],
                        },
                      ],
                    },
                  },
                  <String, Object?>{
                    'section_id': 'cropsown_cropsown_location_section_03',
                    'section_order': 2,
                    'section_register_id': 'register-1',
                    'is_list': false,
                    'section_ui_schema': <String, Object?>{
                      'section-title': 'Crop location',
                      'panels': <Object?>[
                        <String, Object?>{
                          'widgets': <Object?>[
                            <String, Object?>{
                              'widget': 'oan-geo-point',
                              'widget-id': 'point',
                            },
                          ],
                        },
                      ],
                    },
                  },
                  <String, Object?>{
                    'section_id': 'planning',
                    'section_order': 3,
                    'section_register_id': 'register-1',
                    'is_list': false,
                    'section_ui_schema': <String, Object?>{
                      'section-title': 'Planning details',
                      'panels': <Object?>[
                        <String, Object?>{
                          'widgets': <Object?>[
                            <String, Object?>{
                              'widget': 'text',
                              'widget-id': 'land_id',
                              'widget-label': 'Land ID',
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
      },
    );
    expect(form, isNotNull);
    expect(
      form!.sections.map((RegistryIntakeSection section) => section.title),
      <String>['Farmer lookup', 'Planning details'],
    );
  });

  test('registry infers end date ordering after start date', () {
    const RegistryIntakeField end = RegistryIntakeField(
      key: 'end_gc',
      label: 'End date',
      widget: 'date',
      required: false,
      readOnly: false,
      placeholder: '',
      options: <RegistryIntakeOption>[],
      source: null,
      condition: null,
      parentKey: '',
      pattern: '',
      patternMessage: '',
      maxLength: 0,
      equalsPath: '',
      equalsMessage: '',
    );
    const RegistryIntakeField start = RegistryIntakeField(
      key: 'start_gc',
      label: 'Start date',
      widget: 'date',
      required: false,
      readOnly: false,
      placeholder: '',
      options: <RegistryIntakeOption>[],
      source: null,
      condition: null,
      parentKey: '',
      pattern: '',
      patternMessage: '',
      maxLength: 0,
      equalsPath: '',
      equalsMessage: '',
    );
    expect(
      registryEffectiveNotBeforeField(end, <RegistryIntakeField>[start, end]),
      'start_gc',
    );
    expect(
      registryNegativeNumberMessage(
        const RegistryIntakeField(
          key: 'qty',
          label: 'Quantity',
          widget: 'number',
          required: false,
          readOnly: false,
          placeholder: '',
          options: <RegistryIntakeOption>[],
          source: null,
          condition: null,
          parentKey: '',
          pattern: '',
          patternMessage: '',
          maxLength: 0,
          equalsPath: '',
          equalsMessage: '',
        ),
        '-3',
      ),
      'Quantity cannot be negative.',
    );
  });

  test('planning location expands geo hierarchy and map coordinates', () {
    final RegistryIntakeForm? form = registryIntakeFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'form_id': '5bf0068c-ce19-46f8-874c-7147997f793b',
          'form_name': 'cropsown',
          'intake_form': <String, Object?>{
            'form_description': 'Planning intake form',
            'tabs': <Object?>[
              <String, Object?>{
                'sections': <Object?>[
                  <String, Object?>{
                    'section_id': 'cropsown_cropsown_location_section_03',
                    'section_order': 3,
                    'section_register_id':
                        '6b06a95a-9a6c-5a33-a33d-c1625716c59c',
                    'is_list': false,
                    'section_ui_schema': <String, Object?>{
                      'section-title': 'Crop location',
                      'panels': <Object?>[
                        <String, Object?>{
                          'widgets': <Object?>[
                            <String, Object?>{
                              'widget': 'geo-hierarchy',
                              'widget-id': 'cropsown_geo_hierarchy',
                              'widget-label': 'Location',
                              'widget-data-path': <String, Object?>{
                                'hierarchy': '6b06a95a-9a6c-5a33-a33d-c1625716c59c.geo_code_hierarchy_json',
                                'value': '6b06a95a-9a6c-5a33-a33d-c1625716c59c.geo_lowest_level_value_id',
                              },
                            },
                            <String, Object?>{
                              'widget': 'oan-geo-point',
                              'widget-id': 'cropsown_geo_point',
                              'widget-label': 'Map location',
                              'widget-data-path': <String, Object?>{
                                'latitude': '6b06a95a-9a6c-5a33-a33d-c1625716c59c.latitude',
                                'longitude': '6b06a95a-9a6c-5a33-a33d-c1625716c59c.longitude',
                              },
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
      },
    );

    expect(form, isNotNull);
    expect(
      form!.sections.single.fields.map(
        (RegistryIntakeField field) => field.key,
      ),
      <String>['region', 'zone', 'woreda', 'kebele', 'latitude', 'longitude'],
    );
    expect(form.sections.single.fields[1].parentKey, 'region');
    expect(form.sections.single.fields[1].source?.dependsOnParent, isTrue);
  });

  test('harvest and sowing conditions use contains on cluster status', () {
    final RegistryIntakeForm?
    form = registryIntakeFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'form_id': '52150a37-153d-496d-9cd9-2a3815d6e13b',
        'form_name': 'cropsown',
        'intake_form': <String, Object?>{
          'form_description': 'Harvesting intake form',
          'tabs': <Object?>[
            <String, Object?>{
              'sections': <Object?>[
                <String, Object?>{
                  'section_id': 'cropsown_harvest_details_section_01',
                  'section_order': 3,
                  'section_register_id': 'c40d0a7c-9f31-5c89-9743-e83d6d6c7683',
                  'is_list': true,
                  'section_ui_schema': <String, Object?>{
                    'section-title': 'Harvest Details',
                    'panels': <Object?>[
                      <String, Object?>{
                        'widgets': <Object?>[
                          <String, Object?>{
                            'widget': 'dialog-table',
                            'widget-required': true,
                            'widget-data-dialog-title-add': 'Add Harvest',
                            'widget-data-columns': <Object?>[
                              <String, Object?>{
                                'column-key': 'cluster_status',
                                'widget': 'multi-select',
                                'widget-label': 'Cluster / non cluster status',
                              },
                              <String, Object?>{
                                'column-key': 'cluster_name',
                                'widget': 'text',
                                'widget-label':
                                    'Farmer production cluster name',
                                'widget-data-options': <String, Object?>{
                                  'action': 'show',
                                  'condition': <String, Object?>{
                                    'field': 'cluster_status',
                                    'operator': 'contains',
                                    'value': 'CLUSTERED',
                                  },
                                },
                              },
                              <String, Object?>{
                                'column-key': 'commodity',
                                'widget': 'select',
                                'widget-label': 'Actual crop name',
                                'widget-required': true,
                                'widget-data-options': <String, Object?>{
                                  'action': 'show',
                                  'condition': <String, Object?>{
                                    'field': 'cluster_status',
                                    'operator': 'contains',
                                    'value': 'INDEPENDENT',
                                  },
                                },
                              },
                              <String, Object?>{
                                'column-key': 'has_pest_disease',
                                'widget': 'radio',
                                'widget-label': 'Pest / Disease Occurrence',
                                'widget-data-source': <String, Object?>{
                                  'type': 'static',
                                  'options': <Object?>[
                                    <String, Object?>{
                                      'label': 'Yes',
                                      'value': true,
                                    },
                                    <String, Object?>{
                                      'label': 'No',
                                      'value': false,
                                    },
                                  ],
                                },
                              },
                            ],
                          },
                        ],
                      },
                    ],
                  },
                },
                <String, Object?>{
                  'section_id': 'cropsown_infestation_details_section_01',
                  'section_order': 4,
                  'section_register_id': '17cab427-590c-5db2-b6dc-5e224de97f65',
                  'is_list': true,
                  'section_ui_schema': <String, Object?>{
                    'section-title': 'Infestation Incident Details',
                    'panels': <Object?>[
                      <String, Object?>{
                        'widgets': <Object?>[
                          <String, Object?>{
                            'widget': 'dialog-table',
                            'widget-required': false,
                            'widget-data-dialog-title-add':
                                'Add Infestation Incident',
                            'widget-data-columns': <Object?>[
                              <String, Object?>{
                                'column-key': 'land_id',
                                'widget': 'text',
                                'widget-label': 'Land ID',
                                'widget-required': true,
                              },
                            ],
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
    final RegistryIntakeSection harvest = form!.sections.first;
    expect(harvest.addLabel, 'Add Harvest');
    expect(harvest.tableRequired, isTrue);
    expect(harvest.needsRecord, isTrue);
    final RegistryIntakeField clusterName = harvest.fields[1];
    final RegistryIntakeField commodity = harvest.fields[2];
    expect(
      clusterName.visibleIn(<String, Object?>{
        'cluster_status': <String>['CLUSTERED'],
      }),
      isTrue,
    );
    expect(
      clusterName.visibleIn(<String, Object?>{
        'cluster_status': <String>['INDEPENDENT'],
      }),
      isFalse,
    );
    expect(
      commodity.requiredIn(<String, Object?>{
        'cluster_status': <String>['INDEPENDENT'],
      }),
      isTrue,
    );
    expect(
      commodity.requiredIn(<String, Object?>{
        'cluster_status': <String>['CLUSTERED'],
      }),
      isFalse,
    );
    expect(harvest.fields.last.chooses, isTrue);
    expect(form.sections.last.needsRecord, isFalse);
    expect(form.sections.last.addLabel, 'Add Infestation Incident');
  });

  test('actions arrays keep show and require rules together', () {
    final RegistryIntakeForm? form = registryIntakeFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'form_id': '52150a37-153d-496d-9cd9-2a3815d6e13b',
          'form_name': 'cropsown',
          'intake_form': <String, Object?>{
            'tabs': <Object?>[
              <String, Object?>{
                'sections': <Object?>[
                  <String, Object?>{
                    'section_id': 'cropsown_harvest_details_section_01',
                    'is_list': true,
                    'section_ui_schema': <String, Object?>{
                      'section-title': 'Harvest Details',
                      'panels': <Object?>[
                        <String, Object?>{
                          'widgets': <Object?>[
                            <String, Object?>{
                              'widget': 'dialog-table',
                              'widget-required': true,
                              'widget-data-columns': <Object?>[
                                <String, Object?>{
                                  'column-key': 'cluster_land_id',
                                  'widget': 'text',
                                  'widget-label': 'Land ID (cluster)',
                                  'widget-data-options': <String, Object?>{
                                    'actions': <Object?>[
                                      <String, Object?>{
                                        'action': 'show',
                                        'condition': <String, Object?>{
                                          'field': 'cluster_status',
                                          'operator': 'contains',
                                          'value': 'CLUSTERED',
                                        },
                                      },
                                      <String, Object?>{
                                        'action': 'require',
                                        'condition': <String, Object?>{
                                          'field': 'cluster_status',
                                          'operator': 'contains',
                                          'value': 'CLUSTERED',
                                        },
                                      },
                                    ],
                                  },
                                },
                                <String, Object?>{
                                  'column-key': 'land_id',
                                  'widget': 'text',
                                  'widget-label': 'Land ID',
                                  'widget-data-options': <String, Object?>{
                                    'actions': <Object?>[
                                      <String, Object?>{
                                        'action': 'show',
                                        'condition': <String, Object?>{
                                          'field': 'cluster_status',
                                          'operator': 'contains',
                                          'value': 'INDEPENDENT',
                                        },
                                      },
                                      <String, Object?>{
                                        'action': 'require',
                                        'condition': <String, Object?>{
                                          'field': 'cluster_status',
                                          'operator': 'contains',
                                          'value': 'INDEPENDENT',
                                        },
                                      },
                                    ],
                                  },
                                },
                              ],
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
      },
    );

    final RegistryIntakeField clusterLand = form!.sections.single.fields.first;
    final RegistryIntakeField land = form.sections.single.fields.last;
    expect(
      clusterLand.visibleIn(<String, Object?>{
        'cluster_status': <String>['CLUSTERED'],
      }),
      isTrue,
    );
    expect(
      clusterLand.visibleIn(<String, Object?>{
        'cluster_status': <String>['INDEPENDENT'],
      }),
      isFalse,
    );
    expect(
      clusterLand.requiredIn(<String, Object?>{
        'cluster_status': <String>['CLUSTERED'],
      }),
      isTrue,
    );
    expect(
      land.visibleIn(<String, Object?>{
        'cluster_status': <String>['CLUSTERED'],
      }),
      isFalse,
    );
    expect(
      land.requiredIn(<String, Object?>{
        'cluster_status': <String>['INDEPENDENT'],
      }),
      isTrue,
    );
  });

  test('infestation catalog codes match schema nutrient and climate rules', () {
    final RegistryIntakeForm? form = registryIntakeFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'form_id': '4a7c2c98-0ffb-41d8-8fea-f22349823675',
          'form_name': 'cropsown',
          'intake_form': <String, Object?>{
            'tabs': <Object?>[
              <String, Object?>{
                'sections': <Object?>[
                  <String, Object?>{
                    'section_id': 'cropsown_infestation_details_section_01',
                    'is_list': true,
                    'section_ui_schema': <String, Object?>{
                      'section-title': 'Infestation Incident Details',
                      'panels': <Object?>[
                        <String, Object?>{
                          'widgets': <Object?>[
                            <String, Object?>{
                              'widget': 'dialog-table',
                              'widget-required': false,
                              'widget-data-columns': <Object?>[
                                <String, Object?>{
                                  'column-key': 'nutrient_type',
                                  'widget': 'select',
                                  'widget-label': 'Nutrient type',
                                  'widget-data-options': <String, Object?>{
                                    'action': 'show',
                                    'condition': <String, Object?>{
                                      'field': 'infestation_type',
                                      'operator': 'contains',
                                      'value': 'INFESTATION_TYPE_NUTRIENT',
                                    },
                                  },
                                },
                                <String, Object?>{
                                  'column-key': 'shock_type',
                                  'widget': 'select',
                                  'widget-label': 'Shock type',
                                  'widget-data-options': <String, Object?>{
                                    'action': 'show',
                                    'condition': <String, Object?>{
                                      'field': 'infestation_type',
                                      'operator': 'contains',
                                      'value': 'INFESTATION_TYPE_CLIMATE',
                                    },
                                  },
                                },
                              ],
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
      },
    );

    final RegistryIntakeField nutrient = form!.sections.single.fields.first;
    final RegistryIntakeField shock = form.sections.single.fields.last;
    expect(
      nutrient.visibleIn(<String, Object?>{
        'infestation_type': 'INFT_NUTRIENT_DEFICIENCY',
      }),
      isTrue,
    );
    expect(
      shock.visibleIn(<String, Object?>{
        'infestation_type': 'INFT_CLIMATIC_SHOCK',
      }),
      isTrue,
    );
    expect(
      nutrient.visibleIn(<String, Object?>{'infestation_type': 'INFT_PEST'}),
      isFalse,
    );
  });

  test('livestock intake keeps species rules, filters, and hidden fields', () {
    final RegistryIntakeForm? form = registryIntakeFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'form_id': 'e92e8be1-207f-518e-99c2-8bc21cc1f112',
          'form_name': 'livestock',
          'register_id': '997676d3-7008-59f9-b23e-613ad79bbb08',
          'intake_form': <String, Object?>{
            'form_description': 'Livestock intake',
            'tabs': <Object?>[
              <String, Object?>{
                'sections': <Object?>[
                  <String, Object?>{
                    'section_id': 'livestock_animal_details_section_01',
                    'section_order': 4,
                    'section_register_id':
                        '041a9f79-2142-548a-a15b-a4c76fc9f6f7',
                    'is_list': true,
                    'section_ui_schema': <String, Object?>{
                      'section-title': 'Livestock details',
                      'panels': <Object?>[
                        <String, Object?>{
                          'widgets': <Object?>[
                            <String, Object?>{
                              'widget': 'dialog-table',
                              'widget-required': true,
                              'widget-data-dialog-title-add':
                                  'Add livestock details',
                              'widget-data-columns': <Object?>[
                                <String, Object?>{
                                  'column-key': 'species',
                                  'widget': 'select',
                                  'widget-label': 'Species',
                                  'widget-required': true,
                                  'widget-hide-values': <String>[
                                    'EQUINES',
                                    'OTHER',
                                  ],
                                  'widget-copy-attributes': <String, Object?>{
                                    'attributes': <String>[
                                      'requires_ear_tag',
                                      'is_flock_species',
                                    ],
                                    'column': 'species_rules',
                                  },
                                  'widget-data-source': <String, Object?>{
                                    'type': 'api',
                                    'params': <String, Object?>{
                                      'attribute_id': 'LIVESTOCK_SPECIES',
                                      'data_type': 'attribute',
                                    },
                                  },
                                },
                                <String, Object?>{
                                  'column-key': 'breed',
                                  'widget': 'select',
                                  'widget-label': 'Breed',
                                  'widget-filter-by': <String, Object?>{
                                    'attribute': 'species',
                                    'fallback': 'unattributed',
                                    'field': 'species',
                                  },
                                  'widget-data-source': <String, Object?>{
                                    'type': 'api',
                                    'params': <String, Object?>{
                                      'attribute_id': 'LIVESTOCK_BREED',
                                      'data_type': 'attribute',
                                    },
                                  },
                                },
                                <String, Object?>{
                                  'column-key': 'ear_tag_id',
                                  'widget': 'text',
                                  'widget-label': 'Ear tag',
                                  'widget-data-options': <String, Object?>{
                                    'actions': <Object?>[
                                      <String, Object?>{
                                        'action': 'hide',
                                        'condition': <String, Object?>{
                                          'field': 'species_rules',
                                          'operator': 'contains',
                                          'value': 'requires_ear_tag=false',
                                        },
                                      },
                                    ],
                                  },
                                },
                                <String, Object?>{
                                  'column-key': 'quantity',
                                  'widget': 'number',
                                  'widget-label': 'Number of animals',
                                  'widget-data-options': <String, Object?>{
                                    'actions': <Object?>[
                                      <String, Object?>{
                                        'action': 'show',
                                        'condition': <String, Object?>{
                                          'field': 'species_rules',
                                          'operator': 'contains',
                                          'value': 'is_flock_species=true',
                                        },
                                      },
                                      <String, Object?>{
                                        'action': 'require',
                                        'condition': <String, Object?>{
                                          'field': 'species_rules',
                                          'operator': 'contains',
                                          'value': 'is_flock_species=true',
                                        },
                                      },
                                    ],
                                  },
                                },
                                <String, Object?>{
                                  'column-key': 'species_rules',
                                  'widget': 'text',
                                  'widget-label': 'Species rules',
                                  'widget-data-options': <String, Object?>{
                                    'actions': <Object?>[
                                      <String, Object?>{
                                        'action': 'hide',
                                        'condition': <String, Object?>{
                                          'field': 'species_rules',
                                          'operator': 'notEquals',
                                          'value': '__shown_never__',
                                        },
                                      },
                                    ],
                                  },
                                },
                              ],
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
      },
    );

    expect(form?.formName, 'livestock');
    final RegistryIntakeSection section = form!.sections.single;
    expect(section.title, 'Livestock details');
    expect(section.needsRecord, isTrue);
    final RegistryIntakeField species = section.fields.first;
    expect(species.hideValues, <String>['EQUINES', 'OTHER']);
    expect(species.copyColumn, 'species_rules');
    expect(section.fields[1].filterField, 'species');
    expect(section.fields[1].filterFallback, 'unattributed');

    const Map<String, Object?> cattle = <String, Object?>{
      'species_rules': 'requires_ear_tag=true,is_flock_species=false',
    };
    const Map<String, Object?> poultry = <String, Object?>{
      'species_rules': 'requires_ear_tag=false,is_flock_species=true',
    };
    expect(section.fields[2].visibleIn(cattle, hideUntilShown: true), isTrue);
    expect(section.fields[2].visibleIn(poultry, hideUntilShown: true), isFalse);
    expect(section.fields[3].visibleIn(cattle, hideUntilShown: true), isFalse);
    expect(section.fields[3].visibleIn(poultry, hideUntilShown: true), isTrue);
    expect(section.fields[3].requiredIn(poultry, hideUntilShown: true), isTrue);
    expect(
      section.fields.last.visibleIn(cattle, hideUntilShown: true),
      isFalse,
    );
  });

  test('livestock health dates stay hidden until an event type is chosen', () {
    final RegistryIntakeForm? form = registryIntakeFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'form_id': 'e92e8be1-207f-518e-99c2-8bc21cc1f112',
          'form_name': 'livestock',
          'register_id': '997676d3-7008-59f9-b23e-613ad79bbb08',
          'intake_form': <String, Object?>{
            'form_description': 'Livestock intake',
            'tabs': <Object?>[
              <String, Object?>{
                'sections': <Object?>[
                  <String, Object?>{
                    'section_id': 'livestock_health_event_details_section_01',
                    'section_order': 5,
                    'section_register_id': 'health-register',
                    'is_list': true,
                    'section_ui_schema': <String, Object?>{
                      'section-title': 'Health event details',
                      'panels': <Object?>[
                        <String, Object?>{
                          'widgets': <Object?>[
                            <String, Object?>{
                              'widget': 'dialog-table',
                              'widget-data-columns': <Object?>[
                                <String, Object?>{
                                  'column-key': 'event_type',
                                  'widget': 'select',
                                  'widget-label': 'Event type',
                                },
                                <String, Object?>{
                                  'column-key': 'date_onset',
                                  'widget': 'date',
                                  'widget-label': 'Date of onset',
                                  'widget-data-options': <String, Object?>{
                                    'actions': <Object?>[
                                      <String, Object?>{
                                        'action': 'show',
                                        'condition': <String, Object?>{
                                          'field': 'event_type',
                                          'operator': 'notEquals',
                                          'value': 'RECOVERY',
                                        },
                                      },
                                      <String, Object?>{
                                        'action': 'require',
                                        'condition': <String, Object?>{
                                          'field': 'event_type',
                                          'operator': 'notEquals',
                                          'value': 'RECOVERY',
                                        },
                                      },
                                    ],
                                  },
                                },
                                <String, Object?>{
                                  'column-key': 'date_resolution',
                                  'widget': 'date',
                                  'widget-label': 'Date of resolution',
                                  'widget-data-options': <String, Object?>{
                                    'actions': <Object?>[
                                      <String, Object?>{
                                        'action': 'show',
                                        'condition': <String, Object?>{
                                          'field': 'event_type',
                                          'operator': 'notEquals',
                                          'value': 'TREATMENT',
                                        },
                                      },
                                      <String, Object?>{
                                        'action': 'require',
                                        'condition': <String, Object?>{
                                          'field': 'event_type',
                                          'operator': 'equals',
                                          'value': 'RECOVERY',
                                        },
                                      },
                                    ],
                                  },
                                },
                              ],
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
      },
    );

    final RegistryIntakeSection section = form!.sections.single;
    final RegistryIntakeField onset = section.fields[1];
    final RegistryIntakeField resolution = section.fields[2];
    const Map<String, Object?> blank = <String, Object?>{};
    const Map<String, Object?> disease = <String, Object?>{
      'event_type': 'DISEASE',
    };
    const Map<String, Object?> treatment = <String, Object?>{
      'event_type': 'TREATMENT',
    };
    const Map<String, Object?> recovery = <String, Object?>{
      'event_type': 'RECOVERY',
    };

    expect(onset.visibleIn(blank, hideUntilShown: true), isFalse);
    expect(onset.requiredIn(blank, hideUntilShown: true), isFalse);
    expect(resolution.visibleIn(blank, hideUntilShown: true), isFalse);
    expect(resolution.requiredIn(blank, hideUntilShown: true), isFalse);

    expect(onset.visibleIn(disease, hideUntilShown: true), isTrue);
    expect(onset.requiredIn(disease, hideUntilShown: true), isTrue);
    expect(resolution.visibleIn(disease, hideUntilShown: true), isTrue);
    expect(resolution.requiredIn(disease, hideUntilShown: true), isFalse);

    expect(onset.visibleIn(treatment, hideUntilShown: true), isTrue);
    expect(resolution.visibleIn(treatment, hideUntilShown: true), isFalse);

    expect(onset.visibleIn(recovery, hideUntilShown: true), isFalse);
    expect(resolution.visibleIn(recovery, hideUntilShown: true), isTrue);
    expect(resolution.requiredIn(recovery, hideUntilShown: true), isTrue);
  });
}
