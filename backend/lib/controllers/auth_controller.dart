import 'dart:convert';
import 'package:shelf/shelf.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

class AuthController {
  final UserRepository _userRepository = UserRepository();

  Future<Response> register(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body) as Map<String, dynamic>;

      final registration = UserRegistration.fromJson(data);

      if (registration.username.isEmpty ||
          registration.email.isEmpty ||
          registration.password.isEmpty) {
        return Response.badRequest(
          body: jsonEncode({'error': 'All fields are required'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      if (registration.password.length < 6) {
        return Response.badRequest(
          body: jsonEncode({'error': 'Password must be at least 6 characters'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      if (!registration.email.contains('@')) {
        return Response.badRequest(
          body: jsonEncode({'error': 'Invalid email format'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      if (await _userRepository.emailExists(registration.email)) {
        return Response.badRequest(
          body: jsonEncode({'error': 'Email already registered'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      if (await _userRepository.usernameExists(registration.username)) {
        return Response.badRequest(
          body: jsonEncode({'error': 'Username already taken'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final user = await _userRepository.createUser(registration);
      final token = AuthService.generateToken(user.id!);

      return Response.ok(
        jsonEncode({
          'message': 'Registration successful',
          'user': user.toJson(),
          'token': token,
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': 'Server error: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  Future<Response> login(Request request) async {
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body) as Map<String, dynamic>;

      final login = UserLogin.fromJson(data);

      if (login.email.isEmpty || login.password.isEmpty) {
        return Response.badRequest(
          body: jsonEncode({'error': 'Email and password are required'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final user = await _userRepository.authenticate(login.email, login.password);

      if (user == null) {
        return Response.unauthorized(
          body: jsonEncode({'error': 'Invalid email or password'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final token = AuthService.generateToken(user.id!);

      return Response.ok(
        jsonEncode({
          'message': 'Login successful',
          'user': user.toJson(),
          'token': token,
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': 'Server error: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  Future<Response> getUser(Request request) async {
    try {
      final userId = int.tryParse(request.headers['user-id'] ?? '');

      if (userId == null) {
        return Response.badRequest(
          body: jsonEncode({'error': 'User ID is required'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final user = await _userRepository.findById(userId);

      if (user == null) {
        return Response.notFound(
          body: jsonEncode({'error': 'User not found'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({'user': user.toJson()}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': 'Server error: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  Middleware get authMiddleware {
    return (Handler innerHandler) {
      return (Request request) async {
        final userId = request.headers['user-id'];
        final token = request.headers['authorization']?.replaceAll('Bearer ', '');

        if (userId == null || token == null) {
          return Response.unauthorized(
            body: jsonEncode({'error': 'Unauthorized'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        return innerHandler(request);
      };
    };
  }
}
