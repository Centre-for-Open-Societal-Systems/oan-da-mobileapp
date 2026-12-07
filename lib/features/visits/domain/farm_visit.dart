enum VisitStatus { scheduled, dueToday, completed }

/// One row on the visit planner. Sample data for 22 June 2026.
class FarmVisit {
  const FarmVisit({
    required this.time,
    required this.farmer,
    required this.place,
    required this.status,
    this.gatheringId = '',
  });

  final String time;
  final String farmer;
  final String place;
  final VisitStatus status;

  /// Registry gathering id. Empty for a farm visit.
  final String gatheringId;
}

final DateTime sampleVisitDay = DateTime(2026, 6, 22);

const List<FarmVisit> sampleVisits = <FarmVisit>[
  FarmVisit(
    time: '11:35',
    farmer: 'Lelise Gudeta',
    place: 'Bako tibe',
    status: VisitStatus.scheduled,
  ),
  FarmVisit(
    time: '13:50',
    farmer: 'Abebe Kebede',
    place: 'Gedo',
    status: VisitStatus.scheduled,
  ),
  FarmVisit(
    time: '14:35',
    farmer: 'Lelise Gudeta',
    place: 'Bako tibe',
    status: VisitStatus.dueToday,
  ),
  FarmVisit(
    time: '15:45',
    farmer: 'Tedese Alemu',
    place: 'Dendi',
    status: VisitStatus.completed,
  ),
];

bool isSampleVisitDay(DateTime day) {
  return day.year == sampleVisitDay.year &&
      day.month == sampleVisitDay.month &&
      day.day == sampleVisitDay.day;
}

DateTime startOfWeek(DateTime day) {
  final DateTime date = DateTime(day.year, day.month, day.day);
  return date.subtract(Duration(days: date.weekday % 7));
}
