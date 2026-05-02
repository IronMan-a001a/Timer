import 'package:sqlite3/sqlite3.dart';
import '../database.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class UserRepository {
  Future<User?> findByEmail(String email) async {
    final db = await DatabaseHelper.database;
    final results = db.select(
      'SELECT * FROM users WHERE email = ?',
      [email],
    );

    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  Future<User?> findById(int id) async {
    final db = await DatabaseHelper.database;
    final results = db.select(
      'SELECT * FROM users WHERE id = ?',
      [id],
    );

    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  Future<User?> findByUsername(String username) async {
    final db = await DatabaseHelper.database;
    final results = db.select(
      'SELECT * FROM users WHERE username = ?',
      [username],
    );

    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  Future<User> createUser(UserRegistration registration) async {
    final db = await DatabaseHelper.database;
    final passwordHash = AuthService.hashPassword(registration.password);

    db.execute(
      'INSERT INTO users (username, email, password_hash) VALUES (?, ?, ?)',
      [registration.username, registration.email, passwordHash],
    );

    final lastId = db.lastInsertRowId;
    return findById(lastId) as Future<User>;
  }

  Future<bool> emailExists(String email) async {
    final user = await findByEmail(email);
    return user != null;
  }

  Future<bool> usernameExists(String username) async {
    final user = await findByUsername(username);
    return user != null;
  }

  Future<User?> authenticate(String email, String password) async {
    final user = await findByEmail(email);
    if (user == null) return null;

    if (AuthService.verifyPassword(password, user.passwordHash)) {
      return user;
    }
    return null;
  }
}
