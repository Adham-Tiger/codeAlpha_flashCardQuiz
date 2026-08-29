import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/flashcard_model.dart';

abstract class FlashcardLocalDataSource {
  Future<List<FlashcardModel>> getFlashcards();
  Future<void> saveFlashcards(List<FlashcardModel> flashcards);
}

const String cachedFlashcardsKey = 'CACHED_FLASHCARDS';

class FlashcardLocalDataSourceImpl implements FlashcardLocalDataSource {
  final SharedPreferences sharedPreferences;

  FlashcardLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<FlashcardModel>> getFlashcards() async {
    try {
      final jsonString = sharedPreferences.getString(cachedFlashcardsKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        return FlashcardModel.decodeList(jsonString);
      } else {
        // Initialize with high quality default flashcards for immediate visual presentation
        final defaultCards = _getInitialFlashcards();
        await saveFlashcards(defaultCards);
        return defaultCards;
      }
    } catch (e) {
      throw CacheException('Error retrieving flashcards from local storage: $e');
    }
  }

  @override
  Future<void> saveFlashcards(List<FlashcardModel> flashcards) async {
    try {
      final jsonString = FlashcardModel.encodeList(flashcards);
      await sharedPreferences.setString(cachedFlashcardsKey, jsonString);
    } catch (e) {
      throw CacheException('Error saving flashcards to local storage: $e');
    }
  }

  List<FlashcardModel> _getInitialFlashcards() {
    return const [
      FlashcardModel(
        id: '1',
        question: 'What is the primary function of the Domain Layer in Clean Architecture?',
        answer: 'It contains the core business logic, entities, and use cases, remaining completely independent of UI frameworks, databases, and third-party packages.',
      ),
      FlashcardModel(
        id: '2',
        question: 'Explain the Single Responsibility Principle (SRP) in Flutter.',
        answer: 'Each class or widget should have only one reason to change. Widgets focus purely on layout/rendering, Use Cases handle business rules, and Data Sources fetch data.',
      ),
      FlashcardModel(
        id: '3',
        question: 'How does Dependency Inversion (DIP) decouple UI from Data Sources?',
        answer: 'Higher-level modules depend on abstract interfaces (like Repository contracts) rather than concrete implementations. Dependencies are injected at runtime via GetIt.',
      ),
      FlashcardModel(
        id: '4',
        question: 'What is the role of BLoC (Business Logic Component) state management?',
        answer: 'BLoC receives user events from the UI, executes business logic via Use Cases, and emits distinct state objects for the UI to render reactively.',
      ),
      FlashcardModel(
        id: '5',
        question: 'Why use Models in the Data Layer distinct from Domain Entities?',
        answer: 'Models encapsulate serialization logic (like `fromJson` / `toJson`) specific to data sources, keeping domain entities pure and uncluttered.',
      ),
    ];
  }
}
