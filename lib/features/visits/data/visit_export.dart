import '../../../core/l10n/app_localizations.dart';
import '../../da/data/da_services.dart';

const List<String> visitExportHeaders = <String>[
  'Farmer',
  'Farmer ID',
  'Visit ID',
  'Kebele',
  'Purpose',
  'Status',
  'Scheduled',
];

List<List<String>> visitExportRows(
  List<DaVisit> visits,
  AppLocalizations l10n,
) {
  return <List<String>>[
    for (final DaVisit visit in visits) visitExportColumns(visit, l10n),
  ];
}

List<String> visitExportColumns(DaVisit visit, AppLocalizations l10n) {
  final String name = visit.farmerName.isNotEmpty
      ? visit.farmerName
      : (visit.farmerLabel.isEmpty ? l10n.visitsDash : visit.farmerLabel);
  final String status = visit.physicalStatus.trim().isNotEmpty
      ? visit.physicalStatus.trim()
      : visit.uiStatus.trim();
  return <String>[
    name,
    visit.farmerId.isNotEmpty ? visit.farmerId : visit.farmerLabel,
    visit.name,
    visit.kebele.isEmpty ? l10n.visitsDash : visit.kebele,
    visit.purpose,
    status.isEmpty ? l10n.visitsDash : status,
    visit.scheduledAt == null
        ? l10n.visitsDash
        : _visitWhen(visit.scheduledAt!),
  ];
}

String _visitWhen(DateTime at) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final String day = at.day.toString().padLeft(2, '0');
  final String hour = at.hour.toString().padLeft(2, '0');
  final String minute = at.minute.toString().padLeft(2, '0');
  return '${months[at.month - 1]} $day, ${at.year} - $hour:$minute';
}
