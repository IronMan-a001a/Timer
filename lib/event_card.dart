import 'package:flutter/material.dart';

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
}

class EventCard extends StatelessWidget {
  final Event event;
  final Function(Event) onEdit;
  final Function(String) onDelete;

  const EventCard({
    super.key,
    required this.event,
    required this.onEdit,
    required this.onDelete,
  });

  bool get _isEventPast {
    final eventDateTime = DateTime.parse('${event.date}T${event.time}');
    return eventDateTime.isBefore(DateTime.now());
  }

  int get _hoursUntil {
    final eventDateTime = DateTime.parse('${event.date}T${event.time}');
    return eventDateTime.difference(DateTime.now()).inHours;
  }

  bool get _isUpcoming {
    final hours = _hoursUntil;
    return hours <= 24 && hours >= 0;
  }

  @override
  Widget build(BuildContext context) {
    final isPast = _isEventPast;
    final isUpcoming = _isUpcoming;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPast
            ? Colors.grey[50]
            : isUpcoming
                ? Colors.amber[50]
                : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPast
              ? Colors.grey[300]!
              : isUpcoming
                  ? Colors.amber[300]!
                  : Colors.grey[200]!,
        ),
        boxShadow: isUpcoming && !isPast
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (isUpcoming && !isPast)
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 20,
                        color: Colors.amber[600],
                      ),
                    if (isUpcoming && !isPast) const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        event.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: isPast ? Colors.grey[500] : Colors.grey[900],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.calendar_today, _formatDate(event.date)),
                const SizedBox(height: 4),
                _buildInfoRow(Icons.access_time, event.time),
                if (event.reminderMinutes != null) ...[
                  const SizedBox(height: 4),
                  _buildInfoRow(
                      Icons.notifications, '提醒于 ${event.reminderMinutes} 分钟前'),
                ],
                if (event.description != null &&
                    event.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    event.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                if (isUpcoming && !isPast) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '即将到来 ($_hoursUntil小时后)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber[800],
                      ),
                    ),
                  ),
                ],
                if (isPast) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '已过期',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () => onEdit(event),
                icon: Icon(
                  Icons.edit,
                  size: 18,
                  color: Colors.grey[600],
                ),
                tooltip: '编辑',
              ),
              IconButton(
                onPressed: () => onDelete(event.id),
                icon: Icon(
                  Icons.delete,
                  size: 18,
                  color: Colors.red[600],
                ),
                tooltip: '删除',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  String _formatDate(String date) {
    try {
      final dateTime = DateTime.parse(date);
      final months = [
        '1月',
        '2月',
        '3月',
        '4月',
        '5月',
        '6月',
        '7月',
        '8月',
        '9月',
        '10月',
        '11月',
        '12月'
      ];
      return '${dateTime.year}年${months[dateTime.month - 1]}${dateTime.day}日';
    } catch (e) {
      return date;
    }
  }
}
