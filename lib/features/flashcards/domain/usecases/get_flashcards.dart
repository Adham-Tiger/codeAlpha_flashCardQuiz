import '../../../../core/usecase/usecase.dart';
import '../entities/flashcard.dart';
import '../repositories/flashcard_repository.dart';

class GetFlashcardsUseCase implements UseCase<List<Flashcard>, NoParams> {
  final FlashcardRepository repository;

  GetFlashcardsUseCase(this.repository);

  @override
  Future<List<Flashcard>> call(NoParams params) async {
    return await repository.getFlashcards();
  }
}
