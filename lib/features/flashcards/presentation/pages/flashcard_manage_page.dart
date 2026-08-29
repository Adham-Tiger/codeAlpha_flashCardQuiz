import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/flashcard.dart';
import '../bloc/flashcard_bloc.dart';
import '../bloc/flashcard_event.dart';
import '../bloc/flashcard_state.dart';
import '../widgets/flashcard_form_dialog.dart';

class FlashcardManagePage extends StatefulWidget {
  const FlashcardManagePage({super.key});

  @override
  State<FlashcardManagePage> createState() => _FlashcardManagePageState();
}

class _FlashcardManagePageState extends State<FlashcardManagePage> {
  String _searchQuery = '';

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
          'Are you sure you want to remove this flashcard?',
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
        title: const Text('Manage Flashcard Deck'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Card', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (context, state) {
          if (state is FlashcardLoadedState) {
            final filteredCards = state.flashcards.where((card) {
              final query = _searchQuery.toLowerCase();
              return card.question.toLowerCase().contains(query) ||
                  card.answer.toLowerCase().contains(query);
            }).toList();

            return Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search flashcards...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, color: AppTheme.textSecondary),
                              onPressed: () => setState(() => _searchQuery = ''),
                            )
                          : null,
                    ),
                  ),
                ),

                // Flashcard Count Banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Flashcards: ${state.flashcards.length}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        Text(
                          'Showing: ${filteredCards.length}',
                          style: const TextStyle(
                            color: AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Flashcards List View
                Expanded(
                  child: filteredCards.isEmpty
                      ? Center(
                          child: Text(
                            _searchQuery.isNotEmpty
                                ? 'No matching cards found.'
                                : 'Deck is empty.',
                            style: const TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: filteredCards.length,
                          itemBuilder: (context, index) {
                            final card = filteredCards[index];
                            final originalIndex = state.flashcards.indexOf(card);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                                          child: Text(
                                            '${originalIndex + 1}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.primaryLight,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                card.question,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppTheme.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                card.answer,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: AppTheme.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 20, color: AppTheme.surfaceColor),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton.icon(
                                          onPressed: () {
                                            context
                                                .read<FlashcardBloc>()
                                                .add(JumpToCardEvent(originalIndex));
                                            Navigator.pop(context);
                                          },
                                          icon: const Icon(Icons.play_circle_fill_rounded,
                                              size: 18, color: AppTheme.secondaryColor),
                                          label: const Text(
                                            'Study Card',
                                            style: TextStyle(
                                              color: AppTheme.secondaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined,
                                              size: 18, color: AppTheme.textSecondary),
                                          onPressed: () => _showEditDialog(context, card),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded,
                                              size: 18, color: AppTheme.accentColor),
                                          onPressed: () => _confirmDelete(context, card.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }

          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
        },
      ),
    );
  }
}
