import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/pest_classifier_service.dart';
import '../data/pest_history_dao.dart';
import '../data/pest_history_repository.dart';
import '../data/pest_knowledge_seeder.dart';
import '../domain/pest_prediction.dart';
import 'history_controller.dart';
import 'identify_controller.dart';

final pestClassifierProvider = Provider<PestClassifierService>((Ref ref) {
  final PestClassifierService service = PestClassifierService();
  ref.onDispose(service.close);
  return service;
});

final pestHistoryDaoProvider = Provider.autoDispose<PestHistoryDao>((Ref ref) {
  return PestHistoryDao(ref.watch(appDatabaseProvider));
});

final pestHistoryRepositoryProvider =
    Provider.autoDispose<PestHistoryRepository>((Ref ref) {
      return PestHistoryRepository(ref.watch(pestHistoryDaoProvider));
    });

final pestKnowledgeSeederProvider = Provider.autoDispose<PestKnowledgeSeeder>((
  Ref ref,
) {
  return PestKnowledgeSeeder(ref.watch(pestHistoryDaoProvider));
});

final identifyControllerProvider =
    NotifierProvider.autoDispose<IdentifyController, IdentifyState>(
      IdentifyController.new,
    );

final historyControllerProvider =
    AsyncNotifierProvider.autoDispose<
      HistoryController,
      List<PestHistoryEntry>
    >(HistoryController.new);
