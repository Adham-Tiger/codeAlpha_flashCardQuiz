import 'package:equatable/equatable.dart';

/// Clean Architecture Domain Entity
/// Completely decoupled from Flutter framework and external data layers.
class Flashcard extends Equatable {
  final String id;
  final String question;
  final String answer;

  const Flashcard({
    required this.id,
    required this.question,
    required this.answer,
  });

  Flashcard copyWith({
    String? id,
    String? question,
    String? answer,
  }) {
    return Flashcard(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
    );
  }

  @override
  List<Object?> get props => [id, question, answer];
}
