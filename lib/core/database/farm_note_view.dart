/// Plain row the UI and Riverpod can name without Drift's generated types.
class FarmNoteView {
  const FarmNoteView({
    required this.id,
    required this.note,
    required this.syncState,
    this.serverNote,
  });

  final String id;
  final String note;
  final String syncState;
  final String? serverNote;
}
