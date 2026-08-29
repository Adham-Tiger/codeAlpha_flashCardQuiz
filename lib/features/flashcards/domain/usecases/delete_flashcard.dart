import '../../../../core/usecase/usecase.dart';
import '../repositories/flashcard_repository.dart';

class DeleteFlashcardUseCase implements UseCase<void, String> {
  final FlashcardRepository repository;

  DeleteFlashcardUseCase(this.repository);

  @override
  Future<void> call(String id) async {
    return await repository.deleteFlashcard(id);
  }
}
