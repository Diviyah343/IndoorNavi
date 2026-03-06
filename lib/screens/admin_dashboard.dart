import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../models/room.dart';
import '../models/event.dart';
import '../providers/auth_provider.dart';
import '../widgets/shared/simple_floor_map.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  List<Room> _rooms = [];
  List<User> _users = [];
  List<Event> _events = [];

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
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
        name: 'Lecture Hall',
        number: 'LH-201',
        floor: '2',
        building: 'Main',
        x: 50,
        y: 30,
        type: 'classroom',
        capacity: 100,
      ),
      Room(
        id: '3',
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
        id: '4',
        name: 'Library',
        number: 'LIB-001',
        floor: '1',
        building: 'Library',
        x: 30,
        y: 70,
        type: 'classroom',
        capacity: 50,
      ),
    ];

    // Mock users data
    _users = [
      User(
        id: '1',
        email: 'prof1@example.com',
        name: 'Dr. Smith',
        role: UserRole.professor,
        department: 'CS',
        roomNumber: 'PO-301',
      ),
      User(
        id: '2',
        email: 'prof2@example.com',
        name: 'Dr. Johnson',
        role: UserRole.professor,
        department: 'Math',
        roomNumber: 'PO-302',
      ),
      User(
        id: '3',
        email: 'student1@example.com',
        name: 'John Doe',
        role: UserRole.internalStudent,
        department: 'Engineering',
      ),
    ];

    // Mock events data
    _events = [
      Event(
        id: '1',
        title: 'Tech Talk',
        description: 'Latest in AI Technology',
        venue: 'LH-201',
        startTime: DateTime.now().add(Duration(hours: 2)),
        endTime: DateTime.now().add(Duration(hours: 4)),
        organizerId: '1',
        isPublic: true,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        actions: [
          IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
          IconButton(icon: Icon(Icons.person), onPressed: () {}),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildOverviewTab(),
          _buildRoomsTab(),
          _buildUsersTab(),
          _buildEventsTab(),
          _buildFloorPlanTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.room), label: 'Rooms'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Floor Plan'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview Cards
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  'Total Users',
                  _users.length.toString(),
                  Icons.people,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildOverviewCard(
                  'Active Professors',
                  _users
                      .where((u) => u.role == UserRole.professor)
                      .length
                      .toString(),
                  Icons.school,
                  Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  'Total Rooms',
                  _rooms.length.toString(),
                  Icons.room,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildOverviewCard(
                  'Ongoing Events',
                  _events.where((e) => e.isOngoing).length.toString(),
                  Icons.event,
                  Colors.purple,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          Text(
            'Recent Activity',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _buildActivityList(),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Icon(Icons.more_vert, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityList() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.person_add, color: Colors.green),
            title: Text('New user registered'),
            subtitle: Text('student3@example.com'),
            trailing: Text('2 min ago'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.event, color: Colors.blue),
            title: Text('Event created'),
            subtitle: Text('Tech Talk in LH-201'),
            trailing: Text('1 hour ago'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.room, color: Colors.orange),
            title: Text('Room updated'),
            subtitle: Text('CS-101 capacity changed'),
            trailing: Text('3 hours ago'),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search rooms...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _showAddRoomDialog,
                icon: Icon(Icons.add),
                label: Text('Add Room'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _rooms.length,
            itemBuilder: (context, index) {
              final room = _rooms[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: Icon(
                    Icons.room,
                    color: _getRoomTypeColor(room.type),
                  ),
                  title: Text(room.name),
                  subtitle: Text(
                    'Room ${room.number} • Floor ${room.floor} • Capacity: ${room.capacity}',
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') _showEditRoomDialog(room);
                      if (value == 'delete') _deleteRoom(room);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _showAddUserDialog,
                icon: Icon(Icons.add),
                label: Text('Add User'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _users.length,
            itemBuilder: (context, index) {
              final user = _users[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(_getUserRoleIcon(user.role)),
                  ),
                  title: Text(user.name),
                  subtitle: Text(
                    '${user.email} • ${_getUserRoleString(user.role)}',
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'edit', child: Text('Edit Role')),
                      PopupMenuItem(value: 'delete', child: Text('Remove')),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') _showEditUserRoleDialog(user);
                      if (value == 'delete') _deleteUser(user);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search events...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _showAddEventDialog,
                icon: Icon(Icons.add),
                label: Text('Create Event'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _events.length,
            itemBuilder: (context, index) {
              final event = _events[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: Icon(
                    Icons.event,
                    color: event.isOngoing ? Colors.green : Colors.grey,
                  ),
                  title: Text(event.title),
                  subtitle: Text(
                    '${event.venue} • ${_formatDateTime(event.startTime)}',
                  ),
                  trailing: Chip(
                    label: Text(event.isOngoing ? 'Ongoing' : 'Upcoming'),
                    backgroundColor: event.isOngoing
                        ? Colors.green
                        : Colors.grey,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFloorPlanTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Floor Plan Editor',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _showFloorPlanEditor,
                icon: Icon(Icons.edit),
                label: Text('Edit Mode'),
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

  // Helper methods
  Color _getRoomTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'lab':
        return Colors.blue;
      case 'classroom':
        return Colors.green;
      case 'office':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getUserRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.professor:
        return Icons.school;
      case UserRole.internalStudent:
        return Icons.person;
      case UserRole.externalStudent:
        return Icons.person_outline;
      case UserRole.guest:
        return Icons.person_outline;
    }
  }

  String _getUserRoleString(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.professor:
        return 'Professor';
      case UserRole.internalStudent:
        return 'Student';
      case UserRole.externalStudent:
        return 'External Student';
      case UserRole.guest:
        return 'Guest';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // Dialog methods (simplified for demo)
  void _showAddRoomDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Room'),
        content: Text('Room addition dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditRoomDialog(Room room) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Room'),
        content: Text('Edit ${room.name} dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteRoom(Room room) {
    setState(() {
      _rooms.removeWhere((r) => r.id == room.id);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Room deleted')));
  }

  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add User'),
        content: Text('User addition dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditUserRoleDialog(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit User Role'),
        content: Text('Edit ${user.name} role dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteUser(User user) {
    setState(() {
      _users.removeWhere((u) => u.id == user.id);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('User removed')));
  }

  void _showAddEventDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Create Event'),
        content: Text('Event creation dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showFloorPlanEditor() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Floor plan editor mode activated')));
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
        ],
      ),
    );
  }
}
