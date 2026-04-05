import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with TickerProviderStateMixin {
  List<UserStatsData> allUsers = [];
  List<UserStatsData> loggedInUsers = [];
  List<UserStatsData> notLoggedInUsers = [];
  Map<String, dynamic>? dbStats;
  String? selectedUser;
  List<Event> userEvents = [];
  int refreshKey = 0;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    loadData();
    cleanupExpiredSessions();

    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        setState(() {
          refreshKey++;
        });
        loadData();
        cleanupExpiredSessions();
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final statsMaps = await getAllUsersStats();
    final stats = statsMaps.map((map) => UserStatsData.fromMap(map)).toList();

    final dbStatsData = await getDatabaseStats();

    if (mounted) {
      setState(() {
        allUsers = stats;
        loggedInUsers = stats.where((u) => u.isLoggedIn).toList();
        notLoggedInUsers = stats.where((u) => !u.isLoggedIn).toList();
        dbStats = dbStatsData;
      });
    }
  }

  Future<void> handleRefresh() async {
    setState(() {
      refreshKey++;
    });
    await loadData();
  }

  Future<void> handleViewUserEvents(String username) async {
    final events = await getUserEvents(username);
    setState(() {
      selectedUser = username;
      userEvents = events;
    });
  }

  String formatTime(int? timestamp) {
    if (timestamp == null) return '从未';
    final now = DateTime.now();
    final target = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final difference = now.difference(target);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} 年前';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} 个月前';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} 天前';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} 小时前';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} 分钟前';
    } else {
      return '刚刚';
    }
  }

  String formatDateTime(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF0F9FF), Color(0xFFF0FDF4), Color(0xFFFAF5FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                _buildStatsCards(),
                const SizedBox(height: 32),
                _buildUserListCard(),
                const SizedBox(height: 24),
                if (selectedUser != null) _buildUserEventsCard(),
                const SizedBox(height: 24),
                _buildDatabaseInfoCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('返回首页'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      elevation: 1,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '后台管理系统',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '日程提示软件 - 用户与数据管理',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: handleRefresh,
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text('刷新数据'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          '总用户数',
          '${dbStats?['totalUsers'] ?? 0}',
          Colors.grey[600]!,
          Icons.people,
          Colors.grey[600]!,
        ),
        _buildStatCard(
          '当前在线',
          '${loggedInUsers.length}',
          Colors.green[600]!,
          Icons.check_circle,
          Colors.green[600]!,
        ),
        _buildStatCard(
          '离线用户',
          '${notLoggedInUsers.length}',
          Colors.grey[400]!,
          Icons.person_off,
          Colors.grey[400]!,
        ),
        _buildStatCard(
          '总日程数',
          '${dbStats?['totalEvents'] ?? 0}',
          Colors.blue[600]!,
          Icons.calendar_today,
          Colors.blue[600]!,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color valueColor,
    IconData icon,
    Color iconColor,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserListCard() {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
            title: Row(
              children: [
                Icon(Icons.storage, size: 20),
                SizedBox(width: 8),
                Text(
                  '用户管理',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            subtitle: Text('查看所有注册用户及其状态'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: '全部用户 (${allUsers.length})'),
                    Tab(text: '在线用户 (${loggedInUsers.length})'),
                    Tab(text: '离线用户 (${notLoggedInUsers.length})'),
                  ],
                  labelColor: Colors.green[600],
                  unselectedLabelColor: Colors.grey,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 400,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      UserListWidget(
                        users: allUsers,
                        onViewEvents: handleViewUserEvents,
                        formatTime: formatTime,
                        formatDateTime: formatDateTime,
                      ),
                      UserListWidget(
                        users: loggedInUsers,
                        onViewEvents: handleViewUserEvents,
                        formatTime: formatTime,
                        formatDateTime: formatDateTime,
                      ),
                      UserListWidget(
                        users: notLoggedInUsers,
                        onViewEvents: handleViewUserEvents,
                        formatTime: formatTime,
                        formatDateTime: formatDateTime,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserEventsCard() {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '$selectedUser 的日程列表',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedUser = null;
                    });
                  },
                  child: const Text('关闭'),
                ),
              ],
            ),
            subtitle: Text('共 ${userEvents.length} 个日程'),
          ),
          const Divider(),
          if (userEvents.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  '该用户暂无日程',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 400,
                child: ListView.builder(
                  itemCount: userEvents.length,
                  itemBuilder: (context, index) {
                    final event = userEvents[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          event.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 14),
                                const SizedBox(width: 4),
                                Text('${event.date} ${event.time}'),
                              ],
                            ),
                            if (event.description != null &&
                                event.description!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(event.description!),
                            ],
                            if (event.reminderMinutes != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '提前 ${event.reminderMinutes} 分钟提醒',
                                    style: const TextStyle(color: Colors.blue),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDatabaseInfoCard() {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
            title: Row(
              children: [
                Icon(Icons.storage, size: 20),
                SizedBox(width: 8),
                Text(
                  '数据库信息',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 2.5,
              children: [
                _buildInfoRow('数据库名称:', dbStats?['databaseName'] ?? ''),
                _buildInfoRow(
                    '存储键数量:', '${dbStats?['storageKeys']?.length ?? 0}'),
                _buildInfoRow('总会话数:', '${dbStats?['totalSessions'] ?? 0}'),
                _buildInfoRow(
                  '活跃会话:',
                  '${dbStats?['activeSessions'] ?? 0}',
                  valueColor: Colors.green[600],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[600]),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}

class UserListWidget extends StatelessWidget {
  final List<UserStatsData> users;
  final void Function(String) onViewEvents;
  final String Function(int?) formatTime;
  final String Function(int) formatDateTime;

  const UserListWidget({
    super.key,
    required this.users,
    required this.onViewEvents,
    required this.formatTime,
    required this.formatDateTime,
  });

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            '暂无用户',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            user.username,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: user.isLoggedIn
                                  ? Colors.green[100]
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  user.isLoggedIn
                                      ? Icons.refresh
                                      : Icons.cloud_off,
                                  size: 12,
                                  color: user.isLoggedIn
                                      ? Colors.green[700]
                                      : Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user.isLoggedIn ? '在线' : '离线',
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
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => onViewEvents(user.username),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('查看日程'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.mail, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      user.email,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '共 ${user.totalEvents} 个日程',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '注册于: ${formatDateTime(user.createdAt)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (user.isLoggedIn && user.lastActivity != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.local_activity,
                          size: 14, color: Color(0xFF4CAF50)),
                      const SizedBox(width: 4),
                      Text(
                        '最后活动: ${formatTime(user.lastActivity)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.green[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
