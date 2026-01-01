import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../provider/user_provider.dart';
import '../page/login.dart';
import '../page/student_home_page.dart';
import '../page/teacher_home_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  Future<Map<String, dynamic>?> _loadUser(
      BuildContext context,
      User user,
      ) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!doc.exists) return null;

    final data = doc.data()!;
    context.read<UserProvider>().setUser(
      uid: user.uid,
      data: data,
    );


    return data;
  }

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

        if (!snapshot.hasData) {
          return const LoginPage();
        }

        return FutureBuilder<Map<String, dynamic>?>(
          future: _loadUser(context, snapshot.data!),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (!snap.hasData || snap.data == null) {
              return const LoginPage();
            }

            final role = snap.data!['role'];

            if (role == 'admin' || role == 'teacher') {
              return const TeacherHomePage();
            }

            return const DashboardPage();
          },
        );
      },
    );
  }
}
