import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';

void main() {
  test('livestock submissions expose the farmer profile record', () {
    final List<FarmerLivestockEntry> rows = farmerLivestockFromResponse(
      _submission,
    );

    expect(rows, hasLength(1));
    final FarmerLivestockEntry entry = rows.single;
    expect(entry.id, '2026DEC24-3069212431');
    expect(entry.status, 'Pending');
    expect(entry.headCount, 8);
    expect(entry.daName, 'Lami Kuma');
    expect(entry.daMobile, '+251922034620');
    expect(entry.zone, 'Misrak Hararge');
    expect(entry.kebele, 'Damota');
    expect(entry.animals, hasLength(1));
    expect(entry.animals.single.title, 'FLOCK-2026-028');
    expect(
      entry.animals.single.fields.any(
        (({String label, String value}) field) =>
            field.label == 'Quantity' && field.value == '8',
      ),
      isTrue,
    );
    expect(entry.health, hasLength(1));
    expect(
      entry.health.single.fields.any(
        (({String label, String value}) field) =>
            field.label == 'Disease' && field.value.contains('anthrax'),
      ),
      isTrue,
    );
    expect(entry.vaccinations, hasLength(1));
    expect(
      entry.vaccinations.single.fields.any(
        (({String label, String value}) field) =>
            field.label == 'Vaccine' && field.value == 'Newcastle disease',
      ),
      isTrue,
    );
  });

  test('livestock records and drafts read like the web profile', () {
    final List<FarmerLivestockEntry> rows = farmerLivestockFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'livestock': <Object>[
            <String, Object?>{
              'kind': 'submission',
              'application_reference': 'OLD',
              'approval_status': 'APPROVED',
              'last_updated_at': '2026-12-01T00:00:00',
            },
            <String, Object?>{
              'kind': 'submission',
              'application_reference': 'DRAFT-1',
              'approval_status': 'PENDING',
              'draft_status': 'DRAFT',
              'last_updated_at': '2026-12-02T00:00:00',
            },
            <String, Object?>{
              'kind': 'record',
              'internal_record_id': 'h1',
              'functional_record_id': 'LS-9',
              'farmer_id': 'FR-1',
              'last_approved_at': '2026-12-03T00:00:00',
              'geo_code_hierarchy_json': <String, Object?>{
                'hierarchy': <Object>[
                  <String, Object?>{
                    'level': 'zone',
                    'level_value_mnemonic': 'Misrak Hararge',
                  },
                ],
              },
            },
            <String, Object?>{
              'kind': 'record',
              'register_id': '041a9f79-2142-548a-a15b-a4c76fc9f6f7',
              'link_internal_record_id': 'h1',
              'ear_tag_id': 'ET1',
              'health_status': 'HEALTHY',
            },
            <String, Object?>{
              'kind': 'record',
              'register_id': '041a9f79-2142-548a-a15b-a4c76fc9f6f7',
              'link_internal_record_id': 'h1',
              'ear_tag_id': 'ET2',
              'health_status': 'DECEASED',
            },
          ],
        },
      },
    );

    expect(rows.map((FarmerLivestockEntry row) => row.id), <String>[
      'LS-9',
      'DRAFT-1',
    ]);
    expect(rows.first.status, 'Approved');
    expect(rows.first.zone, 'Misrak Hararge');
    expect(rows.first.animals, hasLength(2));
    expect(rows.first.headCount, 1);
    expect(rows.last.status, 'Draft');
  });

  test('ear tag replacements are read from livestock records', () {
    final FarmerLivestockEntry entry = farmerLivestockFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'livestock': <Object>[
            <String, Object?>{
              'kind': 'record',
              'internal_record_id': 'h1',
              'farmer_id': 'FR-1',
            },
            <String, Object?>{
              'kind': 'record',
              'link_internal_record_id': 'h1',
              'ear_tag_id': 'ET1',
              'new_ear_tag_id': 'ET2',
            },
          ],
        },
      },
    ).single;
    expect(entry.retagging.single.title, 'Ear Tag Replacement · ET1 (1 of 1)');
    expect(
      entry.retagging.single.fields,
      contains((label: 'New Ear Tag', value: 'ET2')),
    );
  });

  test('legacy livestock rows still parse id, status, and head count', () {
    final List<FarmerLivestockEntry> rows = farmerLivestockFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'livestock': <Object>[
            <String, Object?>{
              'livestock_id': 'LS-1',
              'status': 'Approved',
              'head_count': 3,
            },
          ],
        },
      },
    );

    expect(rows.single.id, 'LS-1');
    expect(rows.single.status, 'Approved');
    expect(rows.single.headCount, 3);
  });
}

const Map<String, Object?> _submission = <String, Object?>{
  'data': <String, Object?>{
    'farmer_id': 'FR-7969454897',
    'livestock': <Object>[
      <String, Object?>{
        'application_reference': '2026DEC24-3069212431',
        'approval_status': 'PENDING',
        'created_by': 'Lami Kuma',
        'sections': <Object>[
          <String, Object?>{
            'section_id': 'livestock_farmer_lookup',
            'records': <Object>[
              <String, Object?>{
                'farmer_id': 'FR-7969454897',
                'surveyor_name': 'Lami Kuma',
                'surveyor_mobile_number': '+251922034620',
                'region': 'Oromiya',
                'zone': 'Misrak Hararge',
                'woreda': 'Haremaya',
                'kebele': 'Damota',
              },
            ],
          },
          <String, Object?>{
            'section_id': 'livestock_animal_details_section_01',
            'records': <Object>[
              <String, Object?>{
                'secondary_identifier': 'FLOCK-2026-028',
                'species': 'POULTRY',
                'breed': 'BREED_LOCAL',
                'quantity': 8,
                'gender': 'SEX_FEMALE',
                'health_status': 'HEALTHY',
                'vaccination_status': 'NONE',
              },
            ],
          },
          <String, Object?>{
            'section_id': 'livestock_health_event_details_section_01',
            'records': <Object>[
              <String, Object?>{
                'ear_tag_id': 'FLOCK-2026-028',
                'species': 'POULTRY',
                'event_type': 'DISEASE',
                'disease_type': <String>['anthrax', 'blackleg'],
                'is_notifiable': true,
              },
            ],
          },
          <String, Object?>{
            'section_id': 'livestock_vaccination_details_section_01',
            'records': <Object>[
              <String, Object?>{
                'ear_tag_id': 'FLOCK-2026-028',
                'vaccine_type': 'VACCINE_TYPE_NEWCASTLE',
              },
            ],
          },
        ],
      },
    ],
  },
};
