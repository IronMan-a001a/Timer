import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/localDatabase.dart';

class UserStatsData {
  final String username;
  final String email;
  final int createdAt;
  final int totalEvents;
  final bool isLoggedIn;
  final int? lastActivity;
  final int? loginTime;

  UserStatsData({
    required this.username,
    required this.email,
    required this.createdAt,
    required this.totalEvents,
    required this.isLoggedIn,
    this.lastActivity,
    this.loginTime,
  });

  factory UserStatsData.fromMap(Map<String, dynamic> map) {
    return UserStatsData(
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      createdAt: map['createdAt'] ?? 0,
      totalEvents: map['totalEvents'] ?? 0,
      isLoggedIn: map['isLoggedIn'] ?? false,
      lastActivity: map['lastActivity'],
      loginTime: map['loginTime'],
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<UserStatsData> allUsers = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    final statsMaps = await getAllUsersStats();
    final stats = statsMaps.map((map) => UserStatsData.fromMap(map)).toList();
    setState(() {
      allUsers = stats;
    });
  }

  Future<void> handleLogout() async {
    final preferences = await SharedPreferences.getInstance();
    final username = preferences.getString('username');
    if (username != null) {
      await removeSession(username);
    }
    await preferences.remove('isLoggedIn');
    await preferences.remove('username');
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.people, size: 24),
            SizedBox(width: 8),
            Text(
              'Admin Dashboard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.indigo[600],
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: handleLogout,
            icon: const Icon(Icons.logout, size: 20),
            label: const Text('Logout'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        color: Colors.grey[50],
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 1200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[200]!),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'System Users',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage and monitor user accounts and schedule activities.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        headingRowColor:
                            WidgetStateProperty.all(Colors.grey[50]),
                        columns: const [
                          DataColumn(
                            label: Text(
                              'Username',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Email',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Total Events',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(
                            label: Text(
                              'Status',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                        rows: allUsers.isEmpty
                            ? [
                                DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        'No users registered in the system yet.',
                                        style:
                                            TextStyle(color: Colors.grey[600]),
                                      ),
                                    ),
                                    const DataCell(Text('')),
                                    const DataCell(Text('')),
                                    const DataCell(Text('')),
                                  ],
                                ),
                              ]
                            : allUsers.map((user) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        user.username,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        user.email,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.schedule,
                                            size: 16,
                                            color: Colors.indigo[500],
                                          ),
                                          const SizedBox(width: 4),
                                          Text('${user.totalEvents}'),
                                        ],
                                      ),
                                    ),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: user.isLoggedIn
                                              ? Colors.green[50]
                                              : Colors.grey[100],
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: user.isLoggedIn
                                                    ? Colors.green[500]
                                                    : Colors.grey[400],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              user.isLoggedIn
                                                  ? 'Online'
                                                  : 'Offline',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: user.isLoggedIn
                                                    ? Colors.green[700]
                                                    : Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
