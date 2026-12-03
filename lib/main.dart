import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/reward_service.dart';
import 'services/locale_service.dart';
import 'services/progress_service.dart';
import 'services/challenge.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Challenge.I.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RewardService()),
        ChangeNotifierProvider(create: (_) => LocaleService()),
        ChangeNotifierProvider(create: (_) => ProgressService()),
        ChangeNotifierProvider.value(value: Challenge.I),
      ],
      child: const ZukeiPuzzleApp(),
    ),
  );
}

class ZukeiPuzzleApp extends StatelessWidget {
  const ZukeiPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: Challenge.messengerKey,
      title: 'かんがえるん',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
