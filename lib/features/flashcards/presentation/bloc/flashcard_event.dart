import 'package:equatable/equatable.dart';
import '../../domain/entities/flashcard.dart';

abstract class FlashcardEvent extends Equatable {
  const FlashcardEvent();

  @override
  List<Object?> get props => [];
}

class LoadFlashcardsEvent extends FlashcardEvent {}

class AddFlashcardEvent extends FlashcardEvent {
  final Flashcard flashcard;
  const AddFlashcardEvent(this.flashcard);

  @override
  List<Object?> get props => [flashcard];
}

class UpdateFlashcardEvent extends FlashcardEvent {
  final Flashcard flashcard;
  const UpdateFlashcardEvent(this.flashcard);

  @override
  List<Object?> get props => [flashcard];
}

class DeleteFlashcardEvent extends FlashcardEvent {
  final String id;
  const DeleteFlashcardEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class NextFlashcardEvent extends FlashcardEvent {}

class PreviousFlashcardEvent extends FlashcardEvent {}

class ToggleFlipEvent extends FlashcardEvent {}

class JumpToCardEvent extends FlashcardEvent {
  final int index;
  const JumpToCardEvent(this.index);

  @override
  List<Object?> get props => [index];
}
