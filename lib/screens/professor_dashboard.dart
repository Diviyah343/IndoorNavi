import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../models/room.dart';
import '../models/event.dart';
import '../providers/auth_provider.dart';
import '../widgets/shared/simple_floor_map.dart';

class ProfessorDashboard extends StatefulWidget {
  const ProfessorDashboard({super.key});

  @override
  State<ProfessorDashboard> createState() => _ProfessorDashboardState();
}

class _ProfessorDashboardState extends State<ProfessorDashboard> {
  int _selectedIndex = 0;
  List<Event> _todaySchedule = [];
  List<Room> _rooms = [];
  List<String> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
    // Mock today's schedule
    final now = DateTime.now();
    _todaySchedule = [
      Event(
        id: '1',
        title: 'CS101 - Data Structures',
        description: 'Lecture on trees and graphs',
        venue: 'CS-101',
        startTime: DateTime(now.year, now.month, now.day, 9, 0),
        endTime: DateTime(now.year, now.month, now.day, 10, 30),
        organizerId: 'current_professor',
        isPublic: true,
      ),
      Event(
        id: '2',
        title: 'Office Hours',
        description: 'Student consultation',
        venue: 'PO-301',
        startTime: DateTime(now.year, now.month, now.day, 14, 0),
        endTime: DateTime(now.year, now.month, now.day, 16, 0),
        organizerId: 'current_professor',
        isPublic: true,
      ),
      Event(
        id: '3',
        title: 'Faculty Meeting',
        description: 'Department meeting',
        venue: 'Meeting Room A',
        startTime: DateTime(now.year, now.month, now.day, 15, 0),
        endTime: DateTime(now.year, now.month, now.day, 16, 30),
        organizerId: 'admin',
        isPublic: false,
      ),
    ];

    // Mock rooms data
    _rooms = [
      Room(
        id: '1',
        name: 'Computer Lab',
        number: 'CS-101',
        floor: '1',
        building: 'Tech',
        x: 20,
        y: 20,
        type: 'lab',
        capacity: 30,
      ),
      Room(
        id: '2',
        name: 'Professor Office',
        number: 'PO-301',
        floor: '3',
        building: 'Admin',
        x: 70,
        y: 60,
        type: 'office',
        capacity: 5,
      ),
      Room(
        id: '3',
        name: 'Lecture Hall',
        number: 'LH-201',
        floor: '2',
        building: 'Main',
        x: 50,
        y: 30,
        type: 'classroom',
        capacity: 100,
      ),
    ];

    // Mock notifications
    _notifications = [
      'Student John Doe asked for appointment',
      'Room CS-101 booking confirmed for tomorrow',
      'Faculty meeting in 30 minutes',
      'New message from department head',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Professor Dashboard'),
        actions: [
          Stack(
            children: [
              IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
              if (_notifications.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () => _showProfileDialog(user),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildScheduleTab(),
          _buildLocationTab(),
          _buildFloorMapTab(),
          _buildNotificationsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Location',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Floor Map'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's Schedule Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.today, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        'Today\'s Schedule',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Spacer(),
                      Text(
                        _getCurrentDate(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._todaySchedule.map((event) => _buildScheduleItem(event)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  'Set Availability',
                  Icons.toggle_on,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildQuickActionCard(
                  'Update Location',
                  Icons.edit_location,
                  Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  'Book Room',
                  Icons.meeting_room,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildQuickActionCard(
                  'Send Announcement',
                  Icons.announcement,
                  Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(Event event) {
    final isNow = _isEventNow(event);
    final isUpcoming = _isEventUpcoming(event);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: isNow ? Colors.green : Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: isNow ? Colors.green[50] : null,
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isNow ? Colors.green : Colors.grey[300],
          child: Icon(
            _getEventIcon(event.title),
            color: isNow ? Colors.white : Colors.grey[600],
            size: 20,
          ),
        ),
        title: Text(
          event.title,
          style: TextStyle(
            fontWeight: isNow ? FontWeight.bold : FontWeight.normal,
            color: isNow ? Colors.green[800] : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(event.venue), Text(_formatEventTime(event))],
        ),
        trailing: isNow
            ? Chip(
                label: Text('NOW'),
                backgroundColor: Colors.green,
                labelStyle: TextStyle(color: Colors.white, fontSize: 12),
              )
            : isUpcoming
            ? Chip(
                label: Text('UPCOMING'),
                backgroundColor: Colors.orange,
                labelStyle: TextStyle(color: Colors.white, fontSize: 12),
              )
            : null,
      ),
    );
  }

  Widget _buildQuickActionCard(String title, IconData icon, Color color) {
    return Card(
      child: InkWell(
        onTap: () => _handleQuickAction(title),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationTab() {
    final user = Provider.of<AuthProvider>(context).currentUser!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current Location Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Current Location',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.room, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text(
                        user.roomNumber ?? 'Not set',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.access_time, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text('Updated: ${_getCurrentTime()}'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _showLocationUpdateDialog,
                      icon: Icon(Icons.edit_location),
                      label: Text('Update Location'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Availability Status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.toggle_on,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Availability Status',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return SwitchListTile(
                        value: authProvider.currentUser?.isAvailable ?? true,
                        onChanged: (value) {
                          authProvider.updateAvailability(value);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Availability ${value ? "enabled" : "disabled"}',
                              ),
                            ),
                          );
                        },
                        title: Text('Available for Students'),
                        subtitle: Text(
                          authProvider.currentUser?.isAvailable == true
                              ? 'Students can see your location'
                              : 'Location hidden from students',
                        ),
                        activeThumbColor: Colors.green,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Recent Locations
          Text(
            'Recent Locations',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          ...['PO-301', 'CS-101', 'LH-201', 'Library'].map(
            (location) => ListTile(
              leading: Icon(Icons.history, color: Colors.grey[600]),
              title: Text(location),
              subtitle: Text('Visited ${_getRandomTimeAgo()}'),
              trailing: IconButton(
                icon: Icon(Icons.arrow_forward),
                onPressed: () => _navigateToLocation(location),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloorMapTab() {
    final user = Provider.of<AuthProvider>(context).currentUser!;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Floor Map',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.fullscreen),
                onPressed: () {},
                tooltip: 'Fullscreen',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.asset(
                'assets/images/floor_plan.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                'Notifications',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              TextButton(
                onPressed: _clearAllNotifications,
                child: Text('Clear All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notifications',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _notifications.length,
                  itemBuilder: (context, index) {
                    final notification = _notifications[index];
                    return Dismissible(
                      key: Key(notification),
                      onDismissed: (direction) {
                        setState(() {
                          _notifications.removeAt(index);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Notification dismissed')),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.1),
                            child: Icon(
                              Icons.notifications,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          title: Text(notification),
                          subtitle: Text(_getRandomTimeAgo()),
                          trailing: IconButton(
                            icon: Icon(Icons.more_vert),
                            onPressed: () =>
                                _showNotificationOptions(notification),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // Helper methods
  String _getCurrentDate() {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  bool _isEventNow(Event event) {
    final now = DateTime.now();
    return now.isAfter(event.startTime) && now.isBefore(event.endTime);
  }

  bool _isEventUpcoming(Event event) {
    final now = DateTime.now();
    return now.isBefore(event.startTime) &&
        event.startTime.difference(now).inHours <= 2;
  }

  String _formatEventTime(Event event) {
    final start =
        '${event.startTime.hour.toString().padLeft(2, '0')}:${event.startTime.minute.toString().padLeft(2, '0')}';
    final end =
        '${event.endTime.hour.toString().padLeft(2, '0')}:${event.endTime.minute.toString().padLeft(2, '0')}';
    return '$start - $end';
  }

  IconData _getEventIcon(String title) {
    if (title.contains('Office Hours')) return Icons.access_time;
    if (title.contains('Meeting')) return Icons.groups;
    if (title.contains('CS')) return Icons.computer;
    return Icons.event;
  }

  String _getRandomTimeAgo() {
    final times = [
      '5 min ago',
      '15 min ago',
      '1 hour ago',
      '2 hours ago',
      '3 hours ago',
    ];
    return times[(DateTime.now().millisecondsSinceEpoch % times.length)];
  }

  // Action handlers
  void _handleQuickAction(String action) {
    switch (action) {
      case 'Set Availability':
        _showAvailabilityDialog();
        break;
      case 'Update Location':
        _showLocationUpdateDialog();
        break;
      case 'Book Room':
        _showRoomBookingDialog();
        break;
      case 'Send Announcement':
        _showAnnouncementDialog();
        break;
    }
  }

  void _showProfileDialog(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${user.name}'),
            Text('Email: ${user.email}'),
            Text('Role: Professor'),
            if (user.department != null) Text('Department: ${user.department}'),
            if (user.roomNumber != null) Text('Office: ${user.roomNumber}'),
            Text('Available: ${user.isAvailable ? "Yes" : "No"}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Edit Profile'),
          ),
        ],
      ),
    );
  }

  void _showAvailabilityDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Availability'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Set your availability for students'),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text('Available'),
              subtitle: Text('Students can see your location'),
              value:
                  Provider.of<AuthProvider>(context).currentUser?.isAvailable ??
                  true,
              onChanged: (value) {
                Provider.of<AuthProvider>(
                  context,
                  listen: false,
                ).updateAvailability(value);
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLocationUpdateDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your current location'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Room number (e.g., CS-101)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Location updated to ${controller.text}'),
                  ),
                );
              }
            },
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showRoomBookingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Book Room'),
        content: Text('Room booking interface would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Book'),
          ),
        ],
      ),
    );
  }

  void _showAnnouncementDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Send Announcement'),
        content: Text('Announcement composer would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Send'),
          ),
        ],
      ),
    );
  }

  void _navigateToLocation(String location) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Navigating to $location')));
    setState(() => _selectedIndex = 2); // Switch to floor map tab
  }

  void _showRoomDetails(Room room) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(room.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Room Number: ${room.number}'),
            Text('Floor: ${room.floor}'),
            Text('Building: ${room.building}'),
            Text('Type: ${room.type}'),
            Text('Capacity: ${room.capacity}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showLocationUpdateDialog();
            },
            child: Text('Set as Location'),
          ),
        ],
      ),
    );
  }

  void _clearAllNotifications() {
    setState(() {
      _notifications.clear();
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('All notifications cleared')));
  }

  void _showNotificationOptions(String notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Notification Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.mark_email_read),
              title: Text('Mark as read'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Marked as read')));
              },
            ),
            ListTile(
              leading: Icon(Icons.delete),
              title: Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _notifications.remove(notification);
                });
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Notification deleted')));
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
