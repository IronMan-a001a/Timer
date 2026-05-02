# Timer Backend API

A REST API server for the Timer app with SQLite database.

## Features

- User registration
- User login
- JWT token authentication
- User data storage

## Requirements

- Dart SDK 3.11.0 or higher

## Installation

```bash
cd backend
dart pub get
```

## Running the Server

```bash
dart run lib/server.dart
```

The server will start on `http://localhost:8080`

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/register` | Register a new user |
| POST | `/api/login` | Login user |
| GET | `/api/user` | Get user info (requires auth) |
| GET | `/health` | Health check |

## Request/Response Examples

### Register

```bash
curl -X POST http://localhost:8080/api/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"password123"}'
```

### Login

```bash
curl -X POST http://localhost:8080/api/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

## Database

SQLite database file: `timer_users.db`

Tables:
- `users` - User accounts
- `timer_records` - Timer history records
