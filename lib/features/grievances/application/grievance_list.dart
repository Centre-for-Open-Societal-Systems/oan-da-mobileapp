import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/grievance_catalog.dart';

class GrievanceList extends Notifier<List<GrievanceRecord>> {
  @override
  List<GrievanceRecord> build() => seedGrievances();

  void add(GrievanceRecord item) {
    state = <GrievanceRecord>[item, ...state];
  }

  void addNote(String id, GrievanceNote note) {
    state = <GrievanceRecord>[
      for (final GrievanceRecord item in state)
        if (item.id == id)
          item.copyWith(notes: <GrievanceNote>[...item.notes, note])
        else
          item,
    ];
  }
}

final grievanceListProvider =
    NotifierProvider<GrievanceList, List<GrievanceRecord>>(GrievanceList.new);
