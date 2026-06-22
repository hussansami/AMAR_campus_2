import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'splash_screen.dart';
import 'auth/login_screen.dart';
import 'auth/sign_up_screen.dart';
import 'student_homepage.dart';
import 'teacher_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://yrsqocmrcghkzappqdao.supabase.co',
    anonKey: 'sb_publishable_uKPuM2r44SAqUEZG2qOACA_2o-2Jpu3',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Academic App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const InitialRouter(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/home': (context) => const StudentHomepage(),
        '/teacher_dashboard': (context) =>
            const TeacherDashboard(userName: "Teacher"),
      },
    );
  }
}

class InitialRouter extends StatelessWidget {
  const InitialRouter({super.key});

  Future<Widget> _decideRoute() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      bool hasSeenOnboarding = prefs.getBool('seenOnboarding') ?? false;

      // ১. Onboarding চেক
      if (!hasSeenOnboarding) {
        return const SplashScreen();
      }

      // ২. Session চেক — Supabase নিজেই session persist করে
      final session = Supabase.instance.client.auth.currentSession;

      if (session == null) {
        return const LoginScreen();
      }

      final user = session.user;

      // ৩. Database থেকে role এবং name আনো
      final response = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        final role = response['role'];
        final name = response['full_name'] ?? "User";

        if (role == 'Teacher') {
          return TeacherDashboard(userName: name);
        } else {
          return const StudentHomepage();
        }
      } else {
        return const LoginScreen();
      }
    } catch (e) {
      return const LoginScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _decideRoute(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0F111A),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data ?? const LoginScreen();
      },
    );
  }
}
