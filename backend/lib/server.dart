import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'controllers/auth_controller.dart';

void main() async {
  final authController = AuthController();

  final router = Router();

  router.post('/api/register', authController.register);
  router.post('/api/login', authController.login);
  router.get('/api/user', authController.getUser);

  router.get('/health', (Request request) {
    return Response.ok('{"status":"ok"}', headers: {'Content-Type': 'application/json'});
  });

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsMiddleware())
      .addHandler(router.call);

  final port = 8080;
  final server = await shelf_io.serve(handler, 'localhost', port);

  print('🚀 Server running on http://localhost:$port');
  print('📋 Endpoints:');
  print('   POST /api/register - Register new user');
  print('   POST /api/login - Login user');
  print('   GET /api/user - Get user info (requires user-id header)');
  print('   GET /health - Health check');
}

Middleware get _corsMiddleware {
  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }

      final response = await innerHandler(request);
      return response.change(headers: _corsHeaders);
    };
  };
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization, user-id',
};
