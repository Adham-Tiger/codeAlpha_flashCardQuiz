import '../../../../core/usecase/usecase.dart';
import '../entities/flashcard.dart';
import '../repositories/flashcard_repository.dart';

class UpdateFlashcardUseCase implements UseCase<void, Flashcard> {
  final FlashcardRepository repository;

  UpdateFlashcardUseCase(this.repository);

  @override
  Future<void> call(Flashcard params) async {
    return await repository.updateFlashcard(params);
  }
}
