import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/screens/auth/auth.dart';

// Importando Google Fonts
import 'package:google_fonts/google_fonts.dart';

// Firebase imports
import 'package:firebase_core/firebase_core.dart';
import 'package:zanderhub/screens/landing_page.dart';
import 'package:zanderhub/screens/splash.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        // Esto automáticamente usa "Sora" para todos los Text widgets
        textTheme: GoogleFonts.soraTextTheme(),

        // Opcional: Si quieres mantener el color verde fuerte como tema principal
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade700),
      ),
      home: Scaffold(
        body: StreamBuilder(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            // If its checking the token...
            if (snapshot.connectionState == ConnectionState.waiting) {
              return SplashScreen();
            }
            // If the user is logged in...
            if (snapshot.hasData) {
              return LandingPage();
            }
            // If the user is not logged in...
            return Auth();
          },
        ),
      ),
    );
  }
}
