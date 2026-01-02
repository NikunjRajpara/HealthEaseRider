import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// auth
import 'package:firebase_auth/firebase_auth.dart';

// theme
import 'theme/app_theme.dart';

// screens
import 'screens/login_screen.dart';
import 'screens/rider_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const RiderApp());
}

class RiderApp extends StatelessWidget {
  const RiderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HealthEase Rider',
      debugShowCheckedModeBanner: false,

      // ✅ POLISHED THEME
      theme: AppTheme.lightTheme,

      // 🔐 Auth-based routing
      home: const AuthGate(),
    );
  }
}

/// 🔐 Decides where to go based on login state
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // ⏳ Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ✅ Logged in → FULL RIDER APP (with bottom nav)
        if (snapshot.hasData) {
          return const RiderShell();
        }

        // ❌ Not logged in → Login
        return const LoginScreen();
      },
    );
  }
}
