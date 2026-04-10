import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'event_card.dart';
import 'services/api_service.dart';

const String adminEmail = '13661244944@163.com';

enum FilterType { all, today, upcoming }

class AppSettings {
  bool enableDesktopNotification;
  bool enableReminderSound;
  bool enableWakeLock;
  String defaultReminderMinutes;
  FilterType defaultFilter;

  AppSettings({
    this.enableDesktopNotification = true,
    this.enableReminderSound = true,
    this.enableWakeLock = true,
    this.defaultReminderMinutes = '30',
    this.defaultFilter = FilterType.all,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      enableDesktopNotification: json['enableDesktopNotification'] ?? true,
      enableReminderSound: json['enableReminderSound'] ?? true,
      enableWakeLock: json['enableWakeLock'] ?? true,
      defaultReminderMinutes: json['defaultReminderMinutes'] ?? '30',
      defaultFilter: FilterType.values.firstWhere(
        (e) => e.name == json['defaultFilter'],
        orElse: () => FilterType.all,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enableDesktopNotification': enableDesktopNotification,
      'enableReminderSound': enableReminderSound,
      'enableWakeLock': enableWakeLock,
      'defaultReminderMinutes': defaultReminderMinutes,
      'defaultFilter': defaultFilter.name,
    };
  }
}

class ScheduleApp extends StatefulWidget {
  const ScheduleApp({super.key});

  @override
  State<ScheduleApp> createState() => _ScheduleAppState();
}

class _ScheduleAppState extends State<ScheduleApp> {
  List<Event> _events = [];
  bool _showForm = false;
  Event? _editingEvent;
  FilterType _filter = FilterType.all;
  AppSettings _settings = AppSettings();
  String _username = '用户';
  bool _isAdmin = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final username = preferences.getString('username') ?? '用户';
    final isAdmin = username == 'admin';

    final settingsKey = 'appSettings_$username';
    final settingsJson = preferences.getString(settingsKey);
    AppSettings settings = AppSettings();
    if (settingsJson != null) {
      try {
        settings = AppSettings();
      } catch (e) {
        settings = AppSettings();
      }
    }

    List<Event> events = [];
    try {
      final result = await ApiService.getEvents();
      if (result['success'] == true && result['events'] != null) {
        events =
            (result['events'] as List).map((e) => Event.fromJson(e)).toList();
      }
    } catch (e) {
      events = [];
    }

    if (mounted) {
      setState(() {
        _username = username;
        _isAdmin = isAdmin;
        _settings = settings;
        _filter = settings.defaultFilter;
        _events = events;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveEvents() async {}

  Future<void> _saveSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final settingsKey = 'appSettings_$_username';
    await preferences.setString(settingsKey, '{}');
  }

  Future<void> handleLogout() async {
    ApiService.clearToken();
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('isLoggedIn');
    await preferences.remove('username');
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  void handleSaveEvent(Event event) async {
    try {
      if (_editingEvent != null) {
        await ApiService.updateEvent(event.id, {
          'title': event.title,
          'date': event.date,
          'time': event.time,
          'description': event.description,
          'reminderMinutes': event.reminderMinutes,
        });
        setState(() {
          _events = _events.map((e) => e.id == event.id ? event : e).toList();
        });
      } else {
        final result = await ApiService.addEvent(
          title: event.title,
          date: event.date,
          time: event.time,
          description: event.description,
          reminderMinutes: event.reminderMinutes,
        );
        if (result['success'] == true && result['event'] != null) {
          setState(() {
            _events.add(Event.fromJson(result['event']));
          });
        }
      }
    } catch (e) {}
    setState(() {
      _showForm = false;
      _editingEvent = null;
    });
  }

  void handleDeleteEvent(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这个日程吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              await ApiService.deleteEvent(id);
              setState(() {
                _events = _events.where((e) => e.id != id).toList();
              });
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void handleEditEvent(Event event) {
    setState(() {
      _editingEvent = event;
      _showForm = true;
    });
  }

  void handleCancelForm() {
    setState(() {
      _showForm = false;
      _editingEvent = null;
    });
  }

  List<Event> get _filteredEvents {
    List<Event> filtered = List.from(_events);

    filtered = filtered.where((e) {
      try {
        final eventDate = DateTime.parse('${e.date}T${e.time}');
        final now = DateTime.now();

        if (_filter == FilterType.today) {
          return eventDate.year == now.year &&
              eventDate.month == now.month &&
              eventDate.day == now.day;
        } else if (_filter == FilterType.upcoming) {
          return eventDate.isAfter(now);
        }
        return true;
      } catch (e) {
        return true;
      }
    }).toList();

    filtered.sort((a, b) {
      try {
        final dateA = DateTime.parse('${a.date}T${a.time}');
        final dateB = DateTime.parse('${b.date}T${b.time}');
        return dateA.compareTo(dateB);
      } catch (e) {
        return 0;
      }
    });

    return filtered;
  }

  int get _todayCount {
    return _events.where((e) {
      try {
        final eventDate = DateTime.parse('${e.date}T${e.time}');
        final now = DateTime.now();
        return eventDate.year == now.year &&
            eventDate.month == now.month &&
            eventDate.day == now.day;
      } catch (e) {
        return false;
      }
    }).length;
  }

  int get _upcomingCount {
    return _events.where((e) {
      try {
        final eventDate = DateTime.parse('${e.date}T${e.time}');
        return eventDate.isAfter(DateTime.now());
      } catch (e) {
        return false;
      }
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue[50]!,
              Colors.indigo[100]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _isAdmin ? _buildAdminLayout() : _buildUserLayout(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => _showForm = true),
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('添加日程'),
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📅 日程辅助程序',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '管理您的日程，优化每日生活',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '欢迎回来',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
              Text(
                _username,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          if (_isAdmin)
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/admin'),
              icon: const Icon(Icons.settings),
              label: const Text('后台'),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
              ),
            ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: handleLogout,
            icon: const Icon(Icons.logout),
            label: const Text('退出'),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: _buildEventsList(),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: _buildSettingsPanel(),
        ),
      ],
    );
  }

  Widget _buildAdminLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: _buildEventsList(),
    );
  }

  Widget _buildEventsList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              _buildFilterButton(FilterType.all, '全部 (${_events.length})'),
              const SizedBox(width: 8),
              _buildFilterButton(FilterType.today, '今天 ($_todayCount)'),
              const SizedBox(width: 8),
              _buildFilterButton(FilterType.upcoming, '即将到来 ($_upcomingCount)'),
              const Spacer(),
              if (!_isAdmin)
                ElevatedButton.icon(
                  onPressed: () => setState(() => _showForm = true),
                  icon: const Icon(Icons.add),
                  label: const Text('添加日程'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _filteredEvents.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _filteredEvents.length,
                  itemBuilder: (context, index) {
                    final event = _filteredEvents[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EventCard(
                        event: event,
                        onEdit: handleEditEvent,
                        onDelete: handleDeleteEvent,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterButton(FilterType type, String label) {
    final isSelected = _filter == type;
    return ElevatedButton(
      onPressed: () => setState(() => _filter = type),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue[600] : Colors.white,
        foregroundColor: isSelected ? Colors.white : Colors.grey[700],
        elevation: isSelected ? 2 : 0,
      ),
      child: Text(label),
    );
  }

  Widget _buildEmptyState() {
    String message;
    if (_filter == FilterType.all) {
      message = '暂无日程，点击"添加日程"开始创建';
    } else if (_filter == FilterType.today) {
      message = '今天没有安排的日程';
    } else {
      message = '没有即将到来的日程';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('提醒设置', Icons.notifications),
            const Divider(),
            _buildSettingRow(
              '桌面通知',
              '已授权',
              Switch(
                value: _settings.enableDesktopNotification,
                onChanged: (value) {
                  setState(() {
                    _settings.enableDesktopNotification = value;
                  });
                  _saveSettings();
                },
              ),
            ),
            _buildSettingRow(
              '提醒铃声',
              '到达提醒时间时播放声音',
              Switch(
                value: _settings.enableReminderSound,
                onChanged: (value) {
                  setState(() {
                    _settings.enableReminderSound = value;
                  });
                  _saveSettings();
                },
              ),
            ),
            _buildSettingRow(
              '自动亮屏',
              '触发提醒时请求屏幕常亮 30 秒',
              Switch(
                value: _settings.enableWakeLock,
                onChanged: (value) {
                  setState(() {
                    _settings.enableWakeLock = value;
                  });
                  _saveSettings();
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '新日程默认提醒时间',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _settings.defaultReminderMinutes,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: '', child: Text('无提醒')),
                DropdownMenuItem(value: '5', child: Text('5 分钟前')),
                DropdownMenuItem(value: '15', child: Text('15 分钟前')),
                DropdownMenuItem(value: '30', child: Text('30 分钟前')),
                DropdownMenuItem(value: '60', child: Text('1 小时前')),
                DropdownMenuItem(value: '1440', child: Text('1 天前')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _settings.defaultReminderMinutes = value;
                  });
                  _saveSettings();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue[600]),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingRow(String label, String description, Widget trailing) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
