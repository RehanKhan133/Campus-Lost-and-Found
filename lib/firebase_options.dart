import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDVivRqz8dM19CDF-ih6j6YNgmbaQ85XjM',
    appId: '1:104011287663:web:b279287cfd1adda4e5d19a',
    messagingSenderId: '104011287663',
    projectId: 'dhamtor-lost-found',
    authDomain: 'dhamtor-lost-found.firebaseapp.com',
    storageBucket: 'dhamtor-lost-found.firebasestorage.app',
    measurementId: 'G-M5G0JNHC34',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDVivRqz8dM19CDF-ih6j6YNgmbaQ85XjM',
    appId: '1:104011287663:android:fbdbbdb00fbc0e9b5d19a',
    messagingSenderId: '104011287663',
    projectId: 'dhamtor-lost-found',
    storageBucket: 'dhamtor-lost-found.firebasestorage.app',
  );
}