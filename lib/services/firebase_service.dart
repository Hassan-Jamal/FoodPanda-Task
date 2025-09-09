import 'package:firebase_core/firebase_core.dart';
import 'package:food_panda/firebase_options.dart';

class FirebaseService {
  static Future<void> ensureInitialized() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
}

class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform => null;
}
