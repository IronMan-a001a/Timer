import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

const String dbPrefix = '日程提示软件_DB_';
const String usersKey = '${dbPrefix}users';
const String eventsKey = '${dbPrefix}events';
const String sessionsKey = '${dbPrefix}sessions';

class User {
  final String username;
  final String password;
  final String email;
  final int createdAt;

  User({
    required this.username,
    required this.password,
    required this.email,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'email': email,
      'createdAt': createdAt,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['createdAt'] ?? 0,
    );
  }
}

class Event {
  final String id;
  final String username;
  final String title;
  final String date;
  final String time;
  final String? description;
  final int? reminderMinutes;
  final int createdAt;

  Event({
    required this.id,
    required this.username,
    required this.title,
    required this.date,
    required this.time,
    this.description,
    this.reminderMinutes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'title': title,
      'date': date,
      'time': time,
      'description': description,
      'reminderMinutes': reminderMinutes,
      'createdAt': createdAt,
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      description: json['description'],
      reminderMinutes: json['reminderMinutes'],
      createdAt: json['createdAt'] ?? 0,
    );
  }
}

class Session {
  final String username;
  final int loginTime;
  final int lastActivity;

  Session({
    required this.username,
    required this.loginTime,
    required this.lastActivity,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'loginTime': loginTime,
      'lastActivity': lastActivity,
    };
  }

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      username: json['username'] ?? '',
      loginTime: json['loginTime'] ?? 0,
      lastActivity: json['lastActivity'] ?? 0,
    );
  }
}

Future<SharedPreferences> _getPrefs() async {
  return await SharedPreferences.getInstance();
}

Future<void> initDatabase() async {
  final prefs = await _getPrefs();
  
  if (!prefs.containsKey(usersKey)) {
    await prefs.setString(usersKey, jsonEncode([]));
    print('✅ 用户表已创建');
  }
  if (!prefs.containsKey(eventsKey)) {
    await prefs.setString(eventsKey, jsonEncode([]));
    print('✅ 日程表已创建');
  }
  if (!prefs.containsKey(sessionsKey)) {
    await prefs.setString(sessionsKey, jsonEncode([]));
    print('✅ 会话表已创建');
  }
  print('📦 本地数据库"日程提示软件_用户本地数据库"已就绪');
}

List<User> _getAllUsers(List<Map<String, dynamic>> data) {
  return data.map((e) => User.fromJson(e)).toList();
}

void _saveAllUsers(List<User> users, List<Map<String, dynamic>> data) async {
  final prefs = await _getPrefs();
  await prefs.setString(usersKey, jsonEncode(data));
}

Future<Map<String, dynamic>> registerUser(
  String username,
  String password,
  String email,
) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final usersData = jsonDecode(prefs.getString(usersKey) ?? '[]') as List;
  final users = _getAllUsers(usersData.cast<Map<String, dynamic>>());
  
  if (users.any((u) => u.username == username)) {
    return {'success': false, 'message': '用户名已存在'};
  }
  
  final newUser = User(
    username: username,
    password: password,
    email: email,
    createdAt: DateTime.now().millisecondsSinceEpoch,
  );
  
  usersData.add(newUser.toJson());
  await prefs.setString(usersKey, jsonEncode(usersData));
  
  print('✅ 用户 "$username" 注册成功');
  return {'success': true, 'message': '注册成功'};
}

Future<Map<String, dynamic>> loginUser(
  String username,
  String password,
) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final usersData = jsonDecode(prefs.getString(usersKey) ?? '[]') as List;
  final users = _getAllUsers(usersData.cast<Map<String, dynamic>>());
  
  final user = users.firstWhere(
    (u) => u.username == username,
    orElse: () => User(username: '', password: '', email: '', createdAt: 0),
  );
  
  if (user.username.isEmpty) {
    return {'success': false, 'message': '用户名不存在'};
  }
  
  if (user.password != password) {
    return {'success': false, 'message': '密码错误'};
  }
  
  await addSession(username);
  
  print('✅ 用户 "$username" 登录成功');
  return {
    'success': true,
    'message': '登录成功',
    'user': {'username': user.username, 'email': user.email},
  };
}

Future<User?> getUser(String username) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final usersData = jsonDecode(prefs.getString(usersKey) ?? '[]') as List;
  final users = _getAllUsers(usersData.cast<Map<String, dynamic>>());
  
  try {
    return users.firstWhere((u) => u.username == username);
  } catch (e) {
    return null;
  }
}

List<Event> _getAllEvents(List<Map<String, dynamic>> data) {
  return data.map((e) => Event.fromJson(e)).toList();
}

Future<List<Event>> getUserEvents(String username) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final eventsData = jsonDecode(prefs.getString(eventsKey) ?? '[]') as List;
  final events = _getAllEvents(eventsData.cast<Map<String, dynamic>>());
  
  return events.where((e) => e.username == username).toList();
}

Future<Map<String, dynamic>> addEvent(
  String username,
  String title,
  String date,
  String time, {
  String? description,
  int? reminderMinutes,
}) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final eventsData = jsonDecode(prefs.getString(eventsKey) ?? '[]') as List;
  final events = _getAllEvents(eventsData.cast<Map<String, dynamic>>());
  
  final eventId = 'event_${DateTime.now().millisecondsSinceEpoch}_${_randomString(9)}';
  final newEvent = Event(
    id: eventId,
    username: username,
    title: title,
    date: date,
    time: time,
    description: description,
    reminderMinutes: reminderMinutes,
    createdAt: DateTime.now().millisecondsSinceEpoch,
  );
  
  eventsData.add(newEvent.toJson());
  await prefs.setString(eventsKey, jsonEncode(eventsData));
  
  print('✅ 日程 "$title" 已添加');
  return {'success': true, 'message': '日程添加成功', 'eventId': eventId};
}

Future<Map<String, dynamic>> updateEvent(
  String eventId,
  Map<String, dynamic> updates,
) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final eventsData = jsonDecode(prefs.getString(eventsKey) ?? '[]') as List;
  
  final index = eventsData.indexWhere((e) => e['id'] == eventId);
  
  if (index == -1) {
    return {'success': false, 'message': '日程不存在'};
  }
  
  eventsData[index] = {...eventsData[index], ...updates};
  await prefs.setString(eventsKey, jsonEncode(eventsData));
  
  print('✅ 日程已更新');
  return {'success': true, 'message': '日程更新成功'};
}

Future<Map<String, dynamic>> deleteEvent(String eventId) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final eventsData = jsonDecode(prefs.getString(eventsKey) ?? '[]') as List;
  final filtered = eventsData.where((e) => e['id'] != eventId).toList();
  
  if (eventsData.length == filtered.length) {
    return {'success': false, 'message': '日程不存在'};
  }
  
  await prefs.setString(eventsKey, jsonEncode(filtered));
  
  print('✅ 日程已删除');
  return {'success': true, 'message': '日程删除成功'};
}

Future<List<User>> getAllUsers() async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final usersData = jsonDecode(prefs.getString(usersKey) ?? '[]') as List;
  return _getAllUsers(usersData.cast<Map<String, dynamic>>());
}

List<Session> _getAllSessions(List<Map<String, dynamic>> data) {
  return data.map((e) => Session.fromJson(e)).toList();
}

Future<void> addSession(String username) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  final sessions = _getAllSessions(sessionsData.cast<Map<String, dynamic>>());
  
  final existingIndex = sessions.indexWhere((s) => s.username == username);
  
  final now = DateTime.now().millisecondsSinceEpoch;
  final newSession = Session(
    username: username,
    loginTime: now,
    lastActivity: now,
  );
  
  if (existingIndex >= 0) {
    sessionsData[existingIndex] = newSession.toJson();
  } else {
    sessionsData.add(newSession.toJson());
  }
  
  await prefs.setString(sessionsKey, jsonEncode(sessionsData));
}

Future<void> updateSessionActivity(String username) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  
  final sessionIndex = sessionsData.indexWhere((e) => e['username'] == username);
  
  if (sessionIndex >= 0) {
    sessionsData[sessionIndex]['lastActivity'] = DateTime.now().millisecondsSinceEpoch;
    await prefs.setString(sessionsKey, jsonEncode(sessionsData));
  }
}

Future<void> removeSession(String username) async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  final filtered = sessionsData.where((e) => e['username'] != username).toList();
  
  await prefs.setString(sessionsKey, jsonEncode(filtered));
  print('✅ 用户 "$username" 已登出');
}

Future<List<Session>> getActiveSessions() async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  final sessions = _getAllSessions(sessionsData.cast<Map<String, dynamic>>());
  
  final thirtyMinutesAgo = DateTime.now().millisecondsSinceEpoch - (30 * 60 * 1000);
  
  return sessions.where((s) => s.lastActivity > thirtyMinutesAgo).toList();
}

Future<List<Session>> getAllActiveSessions() async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  return _getAllSessions(sessionsData.cast<Map<String, dynamic>>());
}

Future<void> cleanupExpiredSessions() async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  final sessions = _getAllSessions(sessionsData.cast<Map<String, dynamic>>());
  
  final oneDayAgo = DateTime.now().millisecondsSinceEpoch - (24 * 60 * 60 * 1000);
  
  final activeSessions = sessions.where((s) => s.lastActivity > oneDayAgo).toList();
  
  if (sessions.length != activeSessions.length) {
    final removed = sessions.length - activeSessions.length;
    await prefs.setString(sessionsKey, jsonEncode(activeSessions.map((s) => s.toJson()).toList()));
    print('🧹 已清理 $removed 个过期会话');
  }
}

Future<List<Map<String, dynamic>>> getAllUsersStats() async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final usersData = jsonDecode(prefs.getString(usersKey) ?? '[]') as List;
  final users = _getAllUsers(usersData.cast<Map<String, dynamic>>());
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  final sessions = _getAllSessions(sessionsData.cast<Map<String, dynamic>>());
  
  final eventsData = jsonDecode(prefs.getString(eventsKey) ?? '[]') as List;
  final allEvents = _getAllEvents(eventsData.cast<Map<String, dynamic>>());
  
  return users.map((user) {
    final userEvents = allEvents.where((e) => e.username == user.username).toList();
    final userSession = sessions.firstWhere(
      (s) => s.username == user.username,
      orElse: () => Session(username: '', loginTime: 0, lastActivity: 0),
    );
    
    return {
      'username': user.username,
      'email': user.email,
      'createdAt': user.createdAt,
      'totalEvents': userEvents.length,
      'isLoggedIn': userSession.username.isNotEmpty,
      'lastActivity': userSession.lastActivity > 0 ? userSession.lastActivity : null,
      'loginTime': userSession.loginTime > 0 ? userSession.loginTime : null,
    };
  }).toList();
}

Future<Map<String, dynamic>> getDatabaseStats() async {
  await initDatabase();
  final prefs = await _getPrefs();
  
  final usersData = jsonDecode(prefs.getString(usersKey) ?? '[]') as List;
  final users = _getAllUsers(usersData.cast<Map<String, dynamic>>());
  
  final eventsData = jsonDecode(prefs.getString(eventsKey) ?? '[]') as List;
  final events = _getAllEvents(eventsData.cast<Map<String, dynamic>>());
  
  final sessionsData = jsonDecode(prefs.getString(sessionsKey) ?? '[]') as List;
  final sessions = _getAllSessions(sessionsData.cast<Map<String, dynamic>>());
  
  final activeSessions = await getActiveSessions();
  
  final storageKeys = prefs.getKeys().where((k) => k.startsWith(dbPrefix)).toList();
  
  return {
    'databaseName': '日程提示软件_用户本地数据库',
    'totalUsers': users.length,
    'totalEvents': events.length,
    'totalSessions': sessions.length,
    'activeSessions': activeSessions.length,
    'storageKeys': storageKeys,
  };
}

String _randomString(int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final random = DateTime.now().millisecondsSinceEpoch;
  return String.fromCharCodes(
    Iterable.generate(
      length,
      (_) => chars.codeUnitAt(random % chars.length),
    ),
  );
}
