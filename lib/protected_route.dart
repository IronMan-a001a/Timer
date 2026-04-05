import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProtectedRoute extends StatefulWidget {
  final Widget child;

  const ProtectedRoute({super.key, required this.child});

  @override
  State<ProtectedRoute> createState() => _ProtectedRouteState();
}

class _ProtectedRouteState extends State<ProtectedRoute> {
  bool _isChecking = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final preferences = await SharedPreferences.getInstance();
    final isLoggedIn = preferences.getString('isLoggedIn') == 'true';
    final username = preferences.getString('username');

    if (mounted) {
      setState(() {
        _isLoggedIn = isLoggedIn && username != null;
        _isChecking = false;
      });

      if (!_isLoggedIn) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_isLoggedIn) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}
