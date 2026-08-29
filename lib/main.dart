import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'features/flashcards/presentation/bloc/flashcard_bloc.dart';
import 'features/flashcards/presentation/bloc/flashcard_event.dart';
import 'features/flashcards/presentation/pages/flashcard_quiz_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.initDependencyInjection();
  runApp(const FlashcardApp());
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FlashcardBloc>(
      create: (context) => di.sl<FlashcardBloc>()..add(LoadFlashcardsEvent()),
      child: MaterialApp(
        title: 'Flashcard Quiz App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const FlashcardQuizPage(),
      ),
    );
  }
}
