import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/add_flashcard.dart';
import '../../domain/usecases/delete_flashcard.dart';
import '../../domain/usecases/get_flashcards.dart';
import '../../domain/usecases/update_flashcard.dart';
import 'flashcard_event.dart';
import 'flashcard_state.dart';

class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  final GetFlashcardsUseCase getFlashcardsUseCase;
  final AddFlashcardUseCase addFlashcardUseCase;
  final UpdateFlashcardUseCase updateFlashcardUseCase;
  final DeleteFlashcardUseCase deleteFlashcardUseCase;

  FlashcardBloc({
    required this.getFlashcardsUseCase,
    required this.addFlashcardUseCase,
    required this.updateFlashcardUseCase,
    required this.deleteFlashcardUseCase,
  }) : super(FlashcardInitialState()) {
    on<LoadFlashcardsEvent>(_onLoadFlashcards);
    on<AddFlashcardEvent>(_onAddFlashcard);
    on<UpdateFlashcardEvent>(_onUpdateFlashcard);
    on<DeleteFlashcardEvent>(_onDeleteFlashcard);
    on<NextFlashcardEvent>(_onNextFlashcard);
    on<PreviousFlashcardEvent>(_onPreviousFlashcard);
    on<ToggleFlipEvent>(_onToggleFlip);
    on<JumpToCardEvent>(_onJumpToCard);
  }

  Future<void> _onLoadFlashcards(
    LoadFlashcardsEvent event,
    Emitter<FlashcardState> emit,
  ) async {
    emit(FlashcardLoadingState());
    try {
      final cards = await getFlashcardsUseCase(NoParams());
      emit(FlashcardLoadedState(
        flashcards: cards,
        currentIndex: 0,
        isFlipped: false,
      ));
    } catch (e) {
      emit(FlashcardErrorState('Failed to load flashcards: $e'));
    }
  }

  Future<void> _onAddFlashcard(
    AddFlashcardEvent event,
    Emitter<FlashcardState> emit,
  ) async {
    try {
      await addFlashcardUseCase(event.flashcard);
      final cards = await getFlashcardsUseCase(NoParams());
      final newIndex = cards.length - 1;
      emit(FlashcardLoadedState(
        flashcards: cards,
        currentIndex: newIndex >= 0 ? newIndex : 0,
        isFlipped: false,
        toastMessage: 'Flashcard added successfully!',
      ));
    } catch (e) {
      emit(FlashcardErrorState('Failed to add flashcard: $e'));
    }
  }

  Future<void> _onUpdateFlashcard(
    UpdateFlashcardEvent event,
    Emitter<FlashcardState> emit,
  ) async {
    if (state is FlashcardLoadedState) {
      final currentState = state as FlashcardLoadedState;
      try {
        await updateFlashcardUseCase(event.flashcard);
        final cards = await getFlashcardsUseCase(NoParams());
        emit(currentState.copyWith(
          flashcards: cards,
          toastMessage: 'Flashcard updated successfully!',
        ));
      } catch (e) {
        emit(FlashcardErrorState('Failed to update flashcard: $e'));
      }
    }
  }

  Future<void> _onDeleteFlashcard(
    DeleteFlashcardEvent event,
    Emitter<FlashcardState> emit,
  ) async {
    if (state is FlashcardLoadedState) {
      final currentState = state as FlashcardLoadedState;
      try {
        await deleteFlashcardUseCase(event.id);
        final cards = await getFlashcardsUseCase(NoParams());
        int nextIndex = currentState.currentIndex;
        if (nextIndex >= cards.length && cards.isNotEmpty) {
          nextIndex = cards.length - 1;
        }
        emit(FlashcardLoadedState(
          flashcards: cards,
          currentIndex: cards.isEmpty ? 0 : nextIndex,
          isFlipped: false,
          toastMessage: 'Flashcard deleted',
        ));
      } catch (e) {
        emit(FlashcardErrorState('Failed to delete flashcard: $e'));
      }
    }
  }

  void _onNextFlashcard(
    NextFlashcardEvent event,
    Emitter<FlashcardState> emit,
  ) {
    if (state is FlashcardLoadedState) {
      final currentState = state as FlashcardLoadedState;
      if (currentState.flashcards.isNotEmpty) {
        final nextIndex = (currentState.currentIndex + 1) % currentState.flashcards.length;
        emit(currentState.copyWith(
          currentIndex: nextIndex,
          isFlipped: false,
        ));
      }
    }
  }

  void _onPreviousFlashcard(
    PreviousFlashcardEvent event,
    Emitter<FlashcardState> emit,
  ) {
    if (state is FlashcardLoadedState) {
      final currentState = state as FlashcardLoadedState;
      if (currentState.flashcards.isNotEmpty) {
        final prevIndex = (currentState.currentIndex - 1 + currentState.flashcards.length) %
            currentState.flashcards.length;
        emit(currentState.copyWith(
          currentIndex: prevIndex,
          isFlipped: false,
        ));
      }
    }
  }

  void _onToggleFlip(
    ToggleFlipEvent event,
    Emitter<FlashcardState> emit,
  ) {
    if (state is FlashcardLoadedState) {
      final currentState = state as FlashcardLoadedState;
      emit(currentState.copyWith(isFlipped: !currentState.isFlipped));
    }
  }

  void _onJumpToCard(
    JumpToCardEvent event,
    Emitter<FlashcardState> emit,
  ) {
    if (state is FlashcardLoadedState) {
      final currentState = state as FlashcardLoadedState;
      if (event.index >= 0 && event.index < currentState.flashcards.length) {
        emit(currentState.copyWith(
          currentIndex: event.index,
          isFlipped: false,
        ));
      }
    }
  }
}
