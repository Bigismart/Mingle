import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:insta_tok/screens/login/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:insta_tok/screens/main/main_screen.dart';

// IMPORTANT:
// To use Firebase, you need to configure it for both Android and iOS.
//
// Android:
// 1. Go to your Firebase project console.
// 2. Add a new Android app to your project.
// 3. Follow the instructions to download the `google-services.json` file.
// 4. Place the `google-services.json` file in the `android/app` directory of your project.
//
// iOS:
// 1. Go to your Firebase project console.
// 2. Add a new iOS app to your project.
// 3. Follow the instructions to download the `GoogleService-Info.plist` file.
// 4. Open the `ios` directory of your project in Xcode.
// 5. Drag and drop the `GoogleService-Info.plist` file into the `Runner` directory in Xcode.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The user must add their own google-services.json and GoogleService-Info.plist files.
  // After that, this app should work correctly.
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InstaTok',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.active) {
            if (snapshot.hasData) {
              return const MainScreen();
            } else if (snapshot.hasError) {
              return Center(
                child: Text('${snapshot.error}'),
              );
            }
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          return const LoginScreen();
        },
      ),
    );
  }
}
