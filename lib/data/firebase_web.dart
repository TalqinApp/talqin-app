// Firebase for the web build: the web app's settings from the Firebase console (Project settings, Your apps, the web
// app). Public values, not secrets: the browser gets them anyway. While empty, the web build has no sign-in.
import 'package:firebase_core/firebase_core.dart';

const _apiKey = String.fromEnvironment('TALQIN_FIREBASE_API_KEY');
const _appId = String.fromEnvironment('TALQIN_FIREBASE_APP_ID');
const _senderId = String.fromEnvironment('TALQIN_FIREBASE_SENDER_ID');

FirebaseOptions? get firebaseWebOptions => _apiKey.isEmpty || _appId.isEmpty
    ? null
    : const FirebaseOptions(
        apiKey: _apiKey,
        appId: _appId,
        messagingSenderId: _senderId,
        projectId: 'talqin-signin',
        authDomain: 'talqin-signin.firebaseapp.com',
      );
