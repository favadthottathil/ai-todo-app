import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/notes/data/services/openai_service.dart';
import 'features/notes/data/services/voice_input_service.dart';
import 'features/notes/presentation/bloc/note_bloc.dart';
import 'features/notes/presentation/bloc/note_event.dart';
import 'features/notes/presentation/pages/notes_page.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await configureDependencies();

  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<VoiceInputService>(
          create: (_) => getIt<VoiceInputService>(),
        ),
        Provider<GeminiService>(
          create: (_) => getIt<GeminiService>(),
        ),
        BlocProvider(
          create: (context) => getIt<NoteBloc>()..add(GetNotes()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AI Note Pad',
        theme: AppTheme.lightTheme,
        home: const NotesPage(),
      ),
    );
  }
}
