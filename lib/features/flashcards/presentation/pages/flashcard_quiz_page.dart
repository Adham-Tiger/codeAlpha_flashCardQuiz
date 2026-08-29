import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/flashcard.dart';
import '../bloc/flashcard_bloc.dart';
import '../bloc/flashcard_event.dart';
import '../bloc/flashcard_state.dart';
import '../widgets/empty_flashcards_view.dart';
import '../widgets/flashcard_3d_flip_card.dart';
import '../widgets/flashcard_form_dialog.dart';
import '../widgets/quiz_progress_bar.dart';
import 'flashcard_manage_page.dart';

class FlashcardQuizPage extends StatelessWidget {
  const FlashcardQuizPage({super.key});

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => FlashcardFormDialog(
        onSubmit: (question, answer) {
          final newCard = Flashcard(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            question: question,
            answer: answer,
          );
          context.read<FlashcardBloc>().add(AddFlashcardEvent(newCard));
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, Flashcard currentCard) {
    showDialog(
      context: context,
      builder: (dialogContext) => FlashcardFormDialog(
        initialFlashcard: currentCard,
        onSubmit: (question, answer) {
          final updatedCard = currentCard.copyWith(
            question: question,
            answer: answer,
          );
          context.read<FlashcardBloc>().add(UpdateFlashcardEvent(updatedCard));
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, String cardId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.cardBgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Flashcard?', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'Are you sure you want to remove this flashcard from your deck?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<FlashcardBloc>().add(DeleteFlashcardEvent(cardId));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, color: AppTheme.secondaryColor, size: 22),
            SizedBox(width: 8),
            Text('Flashcard Quiz'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Manage All Cards',
            icon: const Icon(Icons.style_rounded, color: AppTheme.textPrimary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<FlashcardBloc>(),
                    child: const FlashcardManagePage(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Add Flashcard',
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryLight),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: BlocConsumer<FlashcardBloc, FlashcardState>(
        listener: (context, state) {
          if (state is FlashcardLoadedState && state.toastMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.toastMessage!),
                backgroundColor: AppTheme.primaryColor,
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
          if (state is FlashcardErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.accentColor,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is FlashcardLoadingState) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          }

          if (state is FlashcardLoadedState) {
            if (state.flashcards.isEmpty) {
              return EmptyFlashcardsView(
                onAddPressed: () => _showAddDialog(context),
              );
            }

            final currentCard = state.currentCard!;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  children: [
                    // Top Progress Bar
                    QuizProgressBar(
                      currentIndex: state.currentIndex,
                      totalCount: state.flashcards.length,
                    ),
                    const SizedBox(height: 20),

                    // Main 3D Flip Flashcard Component
                    Expanded(
                      child: Center(
                        child: Flashcard3DFlipCard(
                          flashcard: currentCard,
                          isFlipped: state.isFlipped,
                          onToggleFlip: () {
                            context.read<FlashcardBloc>().add(ToggleFlipEvent());
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Card Action Controls (Edit & Delete)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Edit Card',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showEditDialog(context, currentCard),
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.surfaceColor,
                            foregroundColor: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        IconButton.filledTonal(
                          tooltip: 'Delete Card',
                          icon: const Icon(Icons.delete_outline_rounded, size: 20),
                          onPressed: () => _confirmDelete(context, currentCard.id),
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.accentColor.withValues(alpha: 0.15),
                            foregroundColor: AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Navigation Controls (Previous & Next Buttons)
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                context.read<FlashcardBloc>().add(PreviousFlashcardEvent());
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppTheme.primaryLight, width: 1.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.primaryLight),
                              label: const Text(
                                'Previous',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                context.read<FlashcardBloc>().add(NextFlashcardEvent());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Text(
                                'Next',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              label: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
