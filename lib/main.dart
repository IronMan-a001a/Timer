import 'package:flutter/material.dart';
import 'login.dart';
import 'sign_up.dart';
import 'welcome.dart';
import 'schedule_app.dart';
import 'AdminPage.dart';

void main() {
  runApp(const TimerApp());
}

class TimerApp extends StatelessWidget {
  const TimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Timer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const Login(),
        '/signup': (context) => const SignUp(),
        '/welcome': (context) => const Welcome(),
        '/app': (context) => const ScheduleApp(),
        '/admin': (context) => const AdminPage(),
      },
    );
  }
}
