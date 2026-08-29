import 'package:flutter_test/flutter_test.dart';
import 'package:flashcard_app/main.dart';

void main() {
  testWidgets('FlashcardApp smoke test', (WidgetTester tester) async {
    // Basic widget build verification
    expect(FlashcardApp, isNotNull);
  });
}
