import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';

void main() {
  test('da-agents response maps the signed-in agent', () {
    final List<DaDirectoryAgent> agents = daAgentsFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'da_id': 'DA-9627590932',
            'designation': 'DA',
            'farmer_count': 3,
            'full_name': 'Suresh Saheb',
            'kebele': 'Lekatit',
            'name': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
            'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
            'region': 'Tigray',
            'woreda': 'Shire Endaslasie town',
            'zone': 'North Western',
            'specialisation': 'Crop',
            'mobile_number': '+251900000000',
            'fayda_id': 'FY-1',
            'is_group': false,
          },
        ],
      },
    );

    expect(agents, hasLength(1));
    expect(agents.single.daId, 'DA-9627590932');
    expect(agents.single.fullName, 'Suresh Saheb');
    expect(
      agents.single.agentUser,
      'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
    );
    expect(
      currentDaAgent(
        agents: agents,
        userId: 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        daId: '',
        fullName: '',
      )?.daId,
      'DA-9627590932',
    );
    expect(
      currentDaAgent(
        agents: agents,
        userId: '',
        daId: 'DA-9627590932',
        fullName: '',
      )?.fullName,
      'Suresh Saheb',
    );
  });

  test('assignment activity dates keep the reference shape', () {
    expect(assignmentActivityWhen('2026-12-14 12:54:00'), '14 Dec · 12:54 PM');
    expect(assignmentActivityWhen('2026-12-13'), '13 Dec');
    expect(
      assignmentActivityWhen('2026-12-08 12:08:35.783933'),
      '8 Dec · 12:08 PM',
    );
    expect(assignmentActivityWhen('2026-12-13 03:54:00'), '13 Dec · 03:54 AM');
  });

  test('kebele assignments parse status and dates', () {
    final List<DaKebeleAssignment> rows = kebeleAssignmentsFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'agent': 'Suresh Saheb',
            'assigned_by': 'pushkar saheb',
            'assignment_id': 'DA-KAS-2026-0000033',
            'assignment_status': 'Effective',
            'da_id': 'DA-9627590932',
            'effective_date': '2026-12-07',
            'farmers': 0,
            'kebele': 'ET01010805',
            'status': 'Active',
            'woreda': 'ET010108',
          },
        ],
      },
    );

    expect(rows.single.isActive, isTrue);
    expect(rows.single.effectiveDate, '2026-12-07');
    expect(
      assignmentBelongsToAgent(
        rows.single,
        userId: 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        daId: 'DA-9627590932',
        fullName: 'Suresh Saheb',
      ),
      isTrue,
    );
  });

  test('farmer-assignments page keeps assigned_at for activity', () {
    final DaFarmerAssignmentPage page = farmerAssignmentsFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'assignments': <Object>[
            <String, Object?>{
              'agent': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
              'agent_name': 'Suresh Saheb',
              'assigned_at': '2026-12-14 12:54:00',
              'assigned_by': '04ecb9e8c937a404010491448f50b9b6@iam.internal',
              'da_id': 'DA-9627590932',
              'farmer_id': 'b9c3b334-6cce-4992-9532-b1ae8064af2a',
              'farmer_name': 'Flamen Cristopher Juli',
              'id': 'FA-2026-0000039',
              'kebele': 'ET01010805',
            },
          ],
          'total': 1,
        },
      },
    );

    expect(page.total, 1);
    expect(page.items.single.farmerName, 'Flamen Cristopher Juli');
    expect(
      assignmentActivityWhen(page.items.single.assignedAt),
      '14 Dec · 12:54 PM',
    );
  });
}
