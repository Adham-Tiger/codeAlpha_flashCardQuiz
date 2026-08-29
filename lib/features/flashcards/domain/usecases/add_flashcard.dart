import '../../../../core/usecase/usecase.dart';
import '../entities/flashcard.dart';
import '../repositories/flashcard_repository.dart';

class AddFlashcardUseCase implements UseCase<void, Flashcard> {
  final FlashcardRepository repository;

  AddFlashcardUseCase(this.repository);

  @override
  Future<void> call(Flashcard params) async {
    return await repository.addFlashcard(params);
  }
}
