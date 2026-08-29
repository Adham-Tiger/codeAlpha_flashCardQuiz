import 'dart:convert';
import '../../domain/entities/flashcard.dart';

class FlashcardModel extends Flashcard {
  const FlashcardModel({
    required super.id,
    required super.question,
    required super.answer,
  });

  factory FlashcardModel.fromJson(Map<String, dynamic> json) {
    return FlashcardModel(
      id: json['id'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
    };
  }

  factory FlashcardModel.fromEntity(Flashcard entity) {
    return FlashcardModel(
      id: entity.id,
      question: entity.question,
      answer: entity.answer,
    );
  }

  static String encodeList(List<FlashcardModel> cards) {
    return json.encode(cards.map((card) => card.toJson()).toList());
  }

  static List<FlashcardModel> decodeList(String rawJson) {
    final List<dynamic> decoded = json.decode(rawJson);
    return decoded.map((item) => FlashcardModel.fromJson(item)).toList();
  }
}
