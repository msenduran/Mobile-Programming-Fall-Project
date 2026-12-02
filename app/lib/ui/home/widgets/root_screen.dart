import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/widgets/sign_in_screen.dart';
import '../../core/session_view_model.dart';
import '../../house/widgets/welcome_screen.dart';
import 'home_screen.dart';

/// The first route of the app. Shows, in order:
/// the sign in screen if nobody is signed in, the welcome screen (create /
/// join) if the user has no house, otherwise the home screen.
///
/// Because this screen watches [SessionViewModel], signing in or out and
/// creating or joining a house only have to update the session and go back
/// to the first route; the right screen is shown here by itself.
class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();

    if (session.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!session.isSignedIn) return const SignInScreen();
    return session.hasHouse ? const HomeScreen() : const WelcomeScreen();
  }
}
