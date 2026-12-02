import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/session_view_model.dart';
import '../../house/widgets/welcome_screen.dart';
import 'home_screen.dart';

/// The first route of the app. Shows the home screen when this phone has a
/// house, and the welcome screen (create / join) when it doesn't.
///
/// Because this screen watches [SessionViewModel], creating, joining or
/// leaving a house only has to update the session and go back to the first
/// route; the right screen is shown here by itself.
class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();

    if (session.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return session.hasHouse ? const HomeScreen() : const WelcomeScreen();
  }
}
