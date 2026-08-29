import '../../domain/entities/flashcard.dart';
import '../../domain/repositories/flashcard_repository.dart';
import '../datasources/flashcard_local_data_source.dart';
import '../models/flashcard_model.dart';

class FlashcardRepositoryImpl implements FlashcardRepository {
  final FlashcardLocalDataSource localDataSource;

  FlashcardRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Flashcard>> getFlashcards() async {
    final models = await localDataSource.getFlashcards();
    return models; // FlashcardModel is a subclass of Flashcard
  }

  @override
  Future<void> addFlashcard(Flashcard flashcard) async {
    final currentModels = await localDataSource.getFlashcards();
    final newModel = FlashcardModel.fromEntity(flashcard);
    final updatedList = List<FlashcardModel>.from(currentModels)..add(newModel);
    await localDataSource.saveFlashcards(updatedList);
  }

  @override
  Future<void> updateFlashcard(Flashcard flashcard) async {
    final currentModels = await localDataSource.getFlashcards();
    final updatedList = currentModels.map((model) {
      if (model.id == flashcard.id) {
        return FlashcardModel.fromEntity(flashcard);
      }
      return model;
    }).toList();
    await localDataSource.saveFlashcards(updatedList);
  }

  @override
  Future<void> deleteFlashcard(String id) async {
    final currentModels = await localDataSource.getFlashcards();
    final updatedList = currentModels.where((model) => model.id != id).toList();
    await localDataSource.saveFlashcards(updatedList);
  }
}
