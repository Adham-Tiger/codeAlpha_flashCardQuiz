import 'package:equatable/equatable.dart';
import '../../domain/entities/flashcard.dart';

abstract class FlashcardState extends Equatable {
  const FlashcardState();

  @override
  List<Object?> get props => [];
}

class FlashcardInitialState extends FlashcardState {}

class FlashcardLoadingState extends FlashcardState {}

class FlashcardLoadedState extends FlashcardState {
  final List<Flashcard> flashcards;
  final int currentIndex;
  final bool isFlipped;
  final String? toastMessage;

  const FlashcardLoadedState({
    required this.flashcards,
    this.currentIndex = 0,
    this.isFlipped = false,
    this.toastMessage,
  });

  Flashcard? get currentCard {
    if (flashcards.isEmpty || currentIndex < 0 || currentIndex >= flashcards.length) {
      return null;
    }
    return flashcards[currentIndex];
  }

  FlashcardLoadedState copyWith({
    List<Flashcard>? flashcards,
    int? currentIndex,
    bool? isFlipped,
    String? toastMessage,
  }) {
    return FlashcardLoadedState(
      flashcards: flashcards ?? this.flashcards,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      toastMessage: toastMessage,
    );
  }

  @override
  List<Object?> get props => [flashcards, currentIndex, isFlipped, toastMessage];
}

class FlashcardErrorState extends FlashcardState {
  final String message;

  const FlashcardErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
