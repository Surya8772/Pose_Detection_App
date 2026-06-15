import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:posedetectionapp/auth/login_page.dart';
import 'package:posedetectionapp/screens/posedetectionapp.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user != null) {
          return PoseDetectionPage(); // safer (no const dependency issues)
        }

        return const LoginPage();
      },
    );
  }
}