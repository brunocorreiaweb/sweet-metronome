import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:beat_master/providers/set_list_provider.dart';
import 'package:beat_master/services/metronome_service.dart';
import 'package:beat_master/ui/metronome_page.dart';

void main() {
  // It's good practice to ensure Flutter bindings are initialized
  // for any async operations before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const BeatMasterApp());
}

class BeatMasterApp extends StatelessWidget {
  const BeatMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Using a MultiProvider in case you want to add more providers later.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SetListProvider(MetronomeService())..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'Beat Master',
        theme: ThemeData.dark().copyWith(
          primaryColor: Colors.tealAccent,
          scaffoldBackgroundColor: const Color(0xFF1E1E1E),
          colorScheme: const ColorScheme.dark().copyWith(
            primary: Colors.tealAccent,
            secondary: Colors.tealAccent,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E1E1E),
            elevation: 0,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.tealAccent,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: Colors.tealAccent),
          )
        ),
        debugShowCheckedModeBanner: false,
        home: const MetronomePage(),
      ),
    );
  }
}
