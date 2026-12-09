import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../navigation/main_screen.dart';
import '../../theme/strikr_theme.dart';
import 'login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: StrikrColors.background,
            body: Center(
              child: CircularProgressIndicator(color: StrikrColors.accent),
            ),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: StrikrColors.background,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not check your sign-in status. '
                  'Check your connection and restart Strikr.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: StrikrColors.textPrimary),
                ),
              ),
            ),
          );
        }

        if (snapshot.data == null) return const LoginPage();
        return MainScreen(
          onSignOut: () => FirebaseAuth.instance.signOut(),
        );
      },
    );
  }
}
