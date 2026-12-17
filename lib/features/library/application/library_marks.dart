import 'package:flutter_riverpod/flutter_riverpod.dart';

class LibraryMarks extends Notifier<LibraryMarkState> {
  @override
  LibraryMarkState build() => const LibraryMarkState();

  void toggleSaved(String id) {
    final Set<String> saved = Set<String>.of(state.saved);
    if (!saved.add(id)) {
      saved.remove(id);
    }
    state = state.copyWith(saved: saved);
  }

  void download(String id) {
    state = state.copyWith(downloaded: <String>{...state.downloaded, id});
  }
}

class LibraryMarkState {
  const LibraryMarkState({
    this.saved = const <String>{},
    this.downloaded = const <String>{},
  });

  final Set<String> saved;
  final Set<String> downloaded;

  bool isSaved(String id) => saved.contains(id);

  bool isDownloaded(String id) => downloaded.contains(id);

  LibraryMarkState copyWith({Set<String>? saved, Set<String>? downloaded}) {
    return LibraryMarkState(
      saved: saved ?? this.saved,
      downloaded: downloaded ?? this.downloaded,
    );
  }
}

final libraryMarksProvider = NotifierProvider<LibraryMarks, LibraryMarkState>(
  LibraryMarks.new,
);
