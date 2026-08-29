import '../entities/flashcard.dart';

/// Abstract contract for Flashcard data operations.
/// Follows Interface Segregation (ISP) & Dependency Inversion (DIP).
abstract class FlashcardRepository {
  Future<List<Flashcard>> getFlashcards();
  Future<void> addFlashcard(Flashcard flashcard);
  Future<void> updateFlashcard(Flashcard flashcard);
  Future<void> deleteFlashcard(String id);
}
