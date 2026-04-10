import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000';

  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, dynamic> get _headers {
    final headers = <String, dynamic>{'Content-Type': 'application/json'};
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static Future<Map<String, dynamic>> register(
    String username,
    String password,
    String email,
  ) async {
    final dio = Dio();
    final response = await dio.post(
      '$baseUrl/api/register',
      data: {
        'username': username,
        'password': password,
        'email': email,
      },
      options: Options(headers: _headers),
    );
    return response.data;
  }

  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final dio = Dio();
    final response = await dio.post(
      '$baseUrl/api/login',
      data: {
        'username': username,
        'password': password,
      },
      options: Options(headers: _headers),
    );
    final data = response.data;
    if (data['success'] == true && data['token'] != null) {
      setToken(data['token']);
    }
    return data;
  }

  static Future<Map<String, dynamic>> getEvents() async {
    final dio = Dio();
    final response = await dio.get(
      '$baseUrl/api/events',
      options: Options(headers: _headers),
    );
    return response.data;
  }

  static Future<Map<String, dynamic>> addEvent({
    required String title,
    required String date,
    required String time,
    String? description,
    int? reminderMinutes,
  }) async {
    final dio = Dio();
    final response = await dio.post(
      '$baseUrl/api/events',
      data: {
        'title': title,
        'date': date,
        'time': time,
        'description': description,
        'reminderMinutes': reminderMinutes,
      },
      options: Options(headers: _headers),
    );
    return response.data;
  }

  static Future<Map<String, dynamic>> updateEvent(
    String eventId,
    Map<String, dynamic> updates,
  ) async {
    final dio = Dio();
    final response = await dio.put(
      '$baseUrl/api/events/$eventId',
      data: updates,
      options: Options(headers: _headers),
    );
    return response.data;
  }

  static Future<Map<String, dynamic>> deleteEvent(String eventId) async {
    final dio = Dio();
    final response = await dio.delete(
      '$baseUrl/api/events/$eventId',
      options: Options(headers: _headers),


    );
    return response.data;
  }
}
