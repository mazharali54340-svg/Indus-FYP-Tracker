import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const String apiKey = 'AIzaSyCuXkMoQFGK0RGljc2zO1Qs_9oLGg-SeEs';
  static const String appId = '1:1085251950820:android:63f7a99a7be840c8da34f1';
  static const String messagingSenderId = '1085251950820';
  static const String projectId = 'indus-fyp-tracker';

  static bool get isConfigured =>
      !apiKey.startsWith('Paste') &&
      !appId.startsWith('paste') &&
      !messagingSenderId.startsWith('paste') &&
      !projectId.startsWith('paste');

  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
  );
}
