import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? initError;
  if (!DefaultFirebaseOptions.isConfigured) {
    initError = 'Firebase is not configured yet. Open lib/firebase_options.dart '
        'and paste the values from your google-services.json file.';
  } else {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      initError = 'Firebase could not start: $e';
    }
  }
  runApp(FypTrackerApp(initError: initError));
}

class FypTrackerApp extends StatelessWidget {
  final String? initError;
  const FypTrackerApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Indus FYP Tracker',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: initError != null
          ? SetupErrorScreen(message: initError!)
          : const SplashScreen(),
    );
  }
}

class SetupErrorScreen extends StatelessWidget {
  final String message;
  const SetupErrorScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup needed')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Center(child: Text(message, textAlign: TextAlign.center)),
      ),
    );
  }
}
