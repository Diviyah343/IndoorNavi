import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../models/room.dart';
import '../models/event.dart';
import '../providers/auth_provider.dart';
import '../widgets/shared/simple_floor_map.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;
  List<User> _professors = [];
  List<Room> _rooms = [];
  List<Event> _events = [];
  List<String> _announcements = [];
  Room? _selectedDestination;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
    // Mock professors data
    _professors = [
      User(
        id: '1',
        email: 'prof1@example.com',
        name: 'Dr. Smith',
        role: UserRole.professor,
        department: 'Computer Science',
        roomNumber: 'PO-301',
        isAvailable: true,
      ),
      User(
        id: '2',
        email: 'prof2@example.com',
        name: 'Dr. Johnson',
        role: UserRole.professor,
        department: 'Mathematics',
        roomNumber: 'PO-302',
        isAvailable: false,
      ),
      User(
        id: '3',
        email: 'prof3@example.com',
        name: 'Dr. Williams',
        role: UserRole.professor,
        department: 'Physics',
        roomNumber: 'PO-303',
        isAvailable: true,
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
        name: 'Library',
        number: 'LIB-001',
        floor: '1',
        building: 'Library',
        x: 30,
        y: 70,
        type: 'classroom',
        capacity: 50,
      ),
      Room(
        id: '4',
        name: 'Study Room',
        number: 'SR-401',
        floor: '4',
        building: 'Library',
        x: 60,
        y: 80,
        type: 'classroom',
        capacity: 10,
      ),
    ];

    // Mock events data
    _events = [
      Event(
        id: '1',
        title: 'Tech Talk: AI Future',
        description: 'Discussion on artificial intelligence advancements',
        venue: 'LH-201',
        startTime: DateTime.now().add(Duration(hours: 3)),
        endTime: DateTime.now().add(Duration(hours: 5)),
        organizerId: '1',
        isPublic: true,
      ),
      Event(
        id: '2',
        title: 'Study Group - Calculus',
        description: 'Collaborative study session',
        venue: 'SR-401',
        startTime: DateTime.now().add(Duration(days: 1)),
        endTime: DateTime.now().add(Duration(days: 1, hours: 2)),
        organizerId: 'student1',
        isPublic: true,
      ),
    ];

    // Mock announcements
    _announcements = [
      'Library extended hours during finals week',
      'New computer lab equipment available in CS-101',
      'Career fair next Friday in Main Hall',
      'System maintenance this weekend - some services may be unavailable',
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Student Dashboard'),
        actions: [
          Stack(
            children: [
              IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
              if (_announcements.isNotEmpty)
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
            onPressed: () => _showProfileDialog(),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildSearchTab(),
          _buildProfessorsTab(),
          _buildNavigationTab(),
          _buildEventsTab(),
          _buildAnnouncementsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Professors',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Navigation'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search professors, rooms, events...',
              prefixIcon: Icon(Icons.search),
              suffixIcon: IconButton(
                icon: Icon(Icons.clear),
                onPressed: () => _searchController.clear(),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              setState(() {}); // Trigger rebuild for search results
            },
          ),

          const SizedBox(height: 16),

          // Quick Search Categories
          Row(
            children: [
              _buildSearchCategory('Professors', Icons.school, Colors.blue),
              const SizedBox(width: 12),
              _buildSearchCategory('Rooms', Icons.room, Colors.green),
              const SizedBox(width: 12),
              _buildSearchCategory('Events', Icons.event, Colors.orange),
            ],
          ),

          const SizedBox(height: 24),

          // Search Results
          Expanded(
            child: _searchController.text.isEmpty
                ? _buildSearchSuggestions()
                : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchCategory(String title, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: () {
            _searchController.text = title;
            setState(() {});
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(height: 8),
                Text(title, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popular Searches',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        ...['Dr. Smith', 'Computer Lab', 'Library', 'Tech Talk'].map(
          (suggestion) => ListTile(
            leading: Icon(Icons.history, color: Colors.grey[600]),
            title: Text(suggestion),
            onTap: () {
              _searchController.text = suggestion;
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    final query = _searchController.text.toLowerCase();
    final filteredProfessors = _professors
        .where(
          (p) =>
              p.name.toLowerCase().contains(query) ||
              p.department!.toLowerCase().contains(query),
        )
        .toList();
    final filteredRooms = _rooms
        .where(
          (r) =>
              r.name.toLowerCase().contains(query) ||
              r.number.toLowerCase().contains(query),
        )
        .toList();
    final filteredEvents = _events
        .where(
          (e) =>
              e.title.toLowerCase().contains(query) ||
              e.description.toLowerCase().contains(query),
        )
        .toList();

    return ListView(
      children: [
        if (filteredProfessors.isNotEmpty) ...[
          Text('Professors', style: Theme.of(context).textTheme.titleMedium),
          ...filteredProfessors.map(
            (professor) => _buildProfessorSearchResult(professor),
          ),
        ],
        if (filteredRooms.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Rooms', style: Theme.of(context).textTheme.titleMedium),
          ...filteredRooms.map((room) => _buildRoomSearchResult(room)),
        ],
        if (filteredEvents.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Events', style: Theme.of(context).textTheme.titleMedium),
          ...filteredEvents.map((event) => _buildEventSearchResult(event)),
        ],
        if (filteredProfessors.isEmpty &&
            filteredRooms.isEmpty &&
            filteredEvents.isEmpty)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No results found',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildProfessorSearchResult(User professor) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(child: Icon(Icons.school)),
        title: Text(professor.name),
        subtitle: Text('${professor.department} • ${professor.roomNumber}'),
        trailing: professor.isAvailable
            ? Chip(
                label: Text('Available'),
                backgroundColor: Colors.green,
                labelStyle: TextStyle(color: Colors.white, fontSize: 12),
              )
            : Chip(
                label: Text('Busy'),
                backgroundColor: Colors.grey,
                labelStyle: TextStyle(color: Colors.white, fontSize: 12),
              ),
        onTap: () => _showProfessorDetails(professor),
      ),
    );
  }

  Widget _buildRoomSearchResult(Room room) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(Icons.room, color: _getRoomTypeColor(room.type)),
        title: Text(room.name),
        subtitle: Text(
          'Room ${room.number} • Floor ${room.floor} • Capacity: ${room.capacity}',
        ),
        trailing: IconButton(
          icon: Icon(Icons.directions),
          onPressed: () {
            _selectedDestination = room;
            setState(() => _selectedIndex = 2); // Navigate to map
          },
        ),
        onTap: () => _showRoomDetails(room),
      ),
    );
  }

  Widget _buildEventSearchResult(Event event) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(Icons.event, color: Colors.orange),
        title: Text(event.title),
        subtitle: Text('${event.venue} • ${_formatDateTime(event.startTime)}'),
        trailing: Chip(
          label: Text(event.isUpcoming ? 'Upcoming' : 'Ongoing'),
          backgroundColor: event.isUpcoming ? Colors.blue : Colors.green,
          labelStyle: TextStyle(color: Colors.white, fontSize: 12),
        ),
        onTap: () => _showEventDetails(event),
      ),
    );
  }

  Widget _buildProfessorsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search professors...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() {}),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _professors.length,
            itemBuilder: (context, index) {
              final professor = _professors[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(child: Icon(Icons.school)),
                  title: Text(professor.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(professor.department ?? ''),
                      Text('Office: ${professor.roomNumber ?? 'Not set'}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      professor.isAvailable
                          ? Chip(
                              label: Text('Available'),
                              backgroundColor: Colors.green,
                              labelStyle: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            )
                          : Chip(
                              label: Text('Busy'),
                              backgroundColor: Colors.grey,
                              labelStyle: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                      IconButton(
                        icon: Icon(Icons.directions),
                        onPressed: () => _navigateToProfessor(professor),
                      ),
                    ],
                  ),
                  onTap: () => _showProfessorDetails(professor),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Floor Navigation',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              if (_selectedDestination != null)
                TextButton(
                  onPressed: () => setState(() => _selectedDestination = null),
                  child: Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectedDestination != null)
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.navigation, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Navigating to: ${_selectedDestination!.name}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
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

  Widget _buildEventsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('Events', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              TextButton(onPressed: () {}, child: Text('View Calendar')),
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
                  leading: Icon(Icons.event, color: _getEventColor(event)),
                  title: Text(event.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.description),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(event.venue),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(_formatDateTime(event.startTime)),
                        ],
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Chip(
                        label: Text(_getEventStatus(event)),
                        backgroundColor: _getEventColor(event),
                        labelStyle: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      IconButton(
                        icon: Icon(Icons.directions),
                        onPressed: () => _navigateToEvent(event),
                      ),
                    ],
                  ),
                  onTap: () => _showEventDetails(event),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnnouncementsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                'Announcements',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              TextButton(
                onPressed: _clearAllAnnouncements,
                child: Text('Mark All Read'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _announcements.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.campaign, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No new announcements',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _announcements.length,
                  itemBuilder: (context, index) {
                    final announcement = _announcements[index];
                    return Dismissible(
                      key: Key(announcement),
                      onDismissed: (direction) {
                        setState(() {
                          _announcements.removeAt(index);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Announcement dismissed')),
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
                              Icons.campaign,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          title: Text(announcement),
                          subtitle: Text(_getRandomTimeAgo()),
                          trailing: IconButton(
                            icon: Icon(Icons.more_vert),
                            onPressed: () =>
                                _showAnnouncementOptions(announcement),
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

  Color _getEventColor(Event event) {
    if (event.isOngoing) return Colors.green;
    if (event.isUpcoming) return Colors.blue;
    return Colors.grey;
  }

  String _getEventStatus(Event event) {
    if (event.isOngoing) return 'Now';
    if (event.isUpcoming) return 'Upcoming';
    return 'Ended';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _getRandomTimeAgo() {
    final times = [
      'Just now',
      '5 min ago',
      '1 hour ago',
      '2 hours ago',
      'Yesterday',
    ];
    return times[(DateTime.now().millisecondsSinceEpoch % times.length)];
  }

  // Dialog and action methods
  void _showProfileDialog() {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Student Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${user.name}'),
            Text('Email: ${user.email}'),
            Text('Role: Student'),
            if (user.department != null) Text('Department: ${user.department}'),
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

  void _showProfessorDetails(User professor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(professor.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Department: ${professor.department}'),
            Text('Office: ${professor.roomNumber}'),
            Text('Email: ${professor.email}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.circle,
                  color: professor.isAvailable ? Colors.green : Colors.grey,
                  size: 12,
                ),
                const SizedBox(width: 8),
                Text(
                  professor.isAvailable
                      ? 'Available for consultation'
                      : 'Currently busy',
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          if (professor.isAvailable)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Appointment request sent')),
                );
              },
              child: Text('Request Appointment'),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToProfessor(professor);
            },
            child: Text('Navigate'),
          ),
        ],
      ),
    );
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
              setState(() {
                _selectedDestination = room;
                _selectedIndex = 2; // Navigate to map
              });
            },
            child: Text('Navigate'),
          ),
        ],
      ),
    );
  }

  void _showEventDetails(Event event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.description),
            const SizedBox(height: 8),
            Text('Venue: ${event.venue}'),
            Text(
              'Time: ${_formatDateTime(event.startTime)} - ${_formatDateTime(event.endTime)}',
            ),
            Text('Status: ${_getEventStatus(event)}'),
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
              _navigateToEvent(event);
            },
            child: Text('Navigate'),
          ),
          if (event.isUpcoming)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Registered for event')));
              },
              child: Text('Register'),
            ),
        ],
      ),
    );
  }

  void _navigateToProfessor(User professor) {
    final room = _rooms
        .where((r) => r.number == professor.roomNumber)
        .firstOrNull;
    if (room != null) {
      setState(() {
        _selectedDestination = room;
        _selectedIndex = 2; // Navigate to map
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Room location not found')));
    }
  }

  void _navigateToEvent(Event event) {
    final room = _rooms.where((r) => r.number == event.venue).firstOrNull;
    if (room != null) {
      setState(() {
        _selectedDestination = room;
        _selectedIndex = 2; // Navigate to map
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Event venue not found')));
    }
  }

  void _clearAllAnnouncements() {
    setState(() {
      _announcements.clear();
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('All announcements marked as read')));
  }

  void _showAnnouncementOptions(String announcement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Announcement Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.share),
              title: Text('Share'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Announcement shared')));
              },
            ),
            ListTile(
              leading: Icon(Icons.delete),
              title: Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _announcements.remove(announcement);
                });
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Announcement deleted')));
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
