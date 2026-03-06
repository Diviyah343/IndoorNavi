import 'package:flutter/material.dart';
import '../models/room.dart';
import '../models/event.dart';
import '../widgets/shared/simple_floor_map.dart';

class GuestScreen extends StatefulWidget {
  const GuestScreen({super.key});

  @override
  State<GuestScreen> createState() => _GuestScreenState();
}

class _GuestScreenState extends State<GuestScreen> {
  int _selectedIndex = 0;
  List<Event> _publicEvents = [];
  List<Room> _rooms = [];
  Event? _selectedEvent;
  Room? _eventVenue;
  bool _isCheckedIn = false;

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
    // Mock public events
    _publicEvents = [
      Event(
        id: '1',
        title: 'Open Day - Campus Tour',
        description: 'Join us for a comprehensive campus tour and information session',
        venue: 'Main Hall',
        startTime: DateTime.now().add(Duration(hours: 1)),
        endTime: DateTime.now().add(Duration(hours: 3)),
        organizerId: 'admin',
        isPublic: true,
      ),
      Event(
        id: '2',
        title: 'Tech Exhibition 2024',
        description: 'Annual technology exhibition featuring student projects',
        venue: 'Exhibition Center',
        startTime: DateTime.now().add(Duration(days: 1)),
        endTime: DateTime.now().add(Duration(days: 1, hours: 4)),
        organizerId: 'cs_dept',
        isPublic: true,
      ),
      Event(
        id: '3',
        title: 'Guest Lecture: Future of AI',
        description: 'Special guest lecture on artificial intelligence advancements',
        venue: 'Lecture Hall A',
        startTime: DateTime.now().add(Duration(days: 2)),
        endTime: DateTime.now().add(Duration(days: 2, hours: 2)),
        organizerId: 'guest_speaker',
        isPublic: true,
      ),
    ];

    // Mock rooms data
    _rooms = [
      Room(id: '1', name: 'Main Hall', number: 'MH-001', floor: '1', building: 'Main', x: 50, y: 30, type: 'classroom', capacity: 200),
      Room(id: '2', name: 'Exhibition Center', number: 'EC-101', floor: '1', building: 'Tech', x: 20, y: 50, type: 'classroom', capacity: 150),
      Room(id: '3', name: 'Lecture Hall A', number: 'LHA-201', floor: '2', building: 'Main', x: 70, y: 40, type: 'classroom', capacity: 100),
      Room(id: '4', name: 'Reception', number: 'REC-001', floor: '1', building: 'Main', x: 50, y: 80, type: 'office', capacity: 20),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visitor Portal'),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showCampusInfo,
          ),
          IconButton(
            icon: Icon(Icons.help_outline),
            onPressed: _showHelpDialog,
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildEventsTab(),
          _buildVenueTab(),
          _buildInfoTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Venue'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'Info'),
        ],
      ),
    );
  }

  Widget _buildEventsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.waving_hand, color: Theme.of(context).primaryColor, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome, Visitor!', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Explore our public events and navigate the campus', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Today's Events
          Text('Today\'s Events', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ..._publicEvents.where((e) => _isToday(e.startTime)).map((event) => _buildEventCard(event)),
          
          const SizedBox(height: 24),
          
          // Upcoming Events
          Text('Upcoming Events', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ..._publicEvents.where((e) => !_isToday(e.startTime)).map((event) => _buildEventCard(event)),
        ],
      ),
    );
  }

  Widget _buildEventCard(Event event) {
    final isToday = _isToday(event.startTime);
    final isNow = _isEventNow(event);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isNow ? Colors.green : Colors.grey[100],
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.event,
                      color: isNow ? Colors.white : Colors.grey[600],
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        event.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: isNow ? Colors.white : null,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isNow)
                      Chip(
                        label: Text('LIVE NOW'),
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(color: Colors.green, fontSize: 12),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isNow ? Colors.white70 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Event Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, size: 20, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text('Venue: ${event.venue}', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 20, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      '${_formatDateTime(event.startTime)} - ${_formatDateTime(event.endTime)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.public, size: 20, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text('Public Event', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _navigateToEvent(event),
                        icon: Icon(Icons.directions),
                        label: Text('Navigate'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (isToday && !_isCheckedIn)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _checkInToEvent(event),
                          icon: Icon(Icons.how_to_reg),
                          label: Text('Check In'),
                        ),
                      ),
                    if (isToday && _isCheckedIn)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: null,
                          icon: Icon(Icons.check_circle),
                          label: Text('Checked In'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.green[50],
                            foregroundColor: Colors.green,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVenueTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Campus Map', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              if (_selectedEvent != null)
                TextButton(
                  onPressed: () => setState(() => _selectedEvent = null),
                  child: Text('Clear Selection'),
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Selected Event Info
          if (_selectedEvent != null)
            Card(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.event, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Navigating to: ${_selectedEvent!.title}',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Venue: ${_selectedEvent!.venue}'),
                    Text('Time: ${_formatDateTime(_selectedEvent!.startTime)}'),
                  ],
                ),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Campus Map
          Expanded(
            child: SimpleFloorMap(
              rooms: _rooms,
              selectedRoom: _eventVenue,
              onRoomTap: (room) => _showRoomDetails(room),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Quick Navigation
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quick Navigation', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildQuickNavButton('Reception', Icons.receipt_long)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildQuickNavButton('Main Hall', Icons.location_city)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _buildQuickNavButton('Exhibition', Icons.museum)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildQuickNavButton('Parking', Icons.local_parking)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickNavButton(String location, IconData icon) {
    return OutlinedButton.icon(
      onPressed: () => _navigateToLocation(location),
      icon: Icon(icon),
      label: Text(location),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Campus Information
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text('Campus Information', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoItem('Campus Hours', '8:00 AM - 10:00 PM (Mon-Fri)', Icons.access_time),
                  _buildInfoItem('Reception', 'Ground Floor, Main Building', Icons.receipt_long),
                  _buildInfoItem('Parking', 'Available at West and East entrances', Icons.local_parking),
                  _buildInfoItem('WiFi', 'Campus-Guest (no password required)', Icons.wifi),
                  _buildInfoItem('Emergency', 'Dial 5555 from campus phones', Icons.emergency),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Facilities
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.business_center, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text('Facilities', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoItem('Library', 'Open to visitors 9:00 AM - 6:00 PM', Icons.library_books),
                  _buildInfoItem('Cafeteria', 'Ground Floor, Main Building', Icons.restaurant),
                  _buildInfoItem('Restrooms', 'Available on all floors', Icons.wc),
                  _buildInfoItem('ATM', 'Near Reception', Icons.atm),
                  _buildInfoItem('Lost & Found', 'Reception Desk', Icons.search),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Guidelines
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.rule, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text('Visitor Guidelines', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildGuidelineItem('Sign in at Reception upon arrival'),
                  _buildGuidelineItem('Wear visitor badge at all times'),
                  _buildGuidelineItem('Follow posted signs and directions'),
                  _buildGuidelineItem('Respect ongoing classes and meetings'),
                  _buildGuidelineItem('No photography in restricted areas'),
                  _buildGuidelineItem('Keep noise levels to minimum'),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Contact
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.contact_phone, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text('Contact Information', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoItem('Reception', '+1-234-567-8900', Icons.phone),
                  _buildInfoItem('Email', 'visitors@campus.edu', Icons.email),
                  _buildInfoItem('Website', 'www.campus.edu/visitors', Icons.language),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                Text(value, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidelineItem(String guideline) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 16, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(guideline)),
        ],
      ),
    );
  }

  // Helper methods
  bool _isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.day == now.day && dateTime.month == now.month && dateTime.year == now.year;
  }

  bool _isEventNow(Event event) {
    final now = DateTime.now();
    return now.isAfter(event.startTime) && now.isBefore(event.endTime);
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // Action methods
  void _navigateToEvent(Event event) {
    final venue = _rooms.where((r) => r.name.contains(event.venue.split(' ').first) || r.number == event.venue).firstOrNull;
    if (venue != null) {
      setState(() {
        _selectedEvent = event;
        _eventVenue = venue;
        _selectedIndex = 1; // Switch to venue tab
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Venue location not found')));
    }
  }

  void _checkInToEvent(Event event) {
    setState(() {
      _isCheckedIn = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Checked in to ${event.title}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _navigateToLocation(String location) {
    final room = _rooms.where((r) => r.name.toLowerCase().contains(location.toLowerCase())).firstOrNull;
    if (room != null) {
      setState(() {
        _eventVenue = room;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Navigating to $location')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Location not found')));
    }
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
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Close')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _eventVenue = room);
            },
            child: Text('Navigate Here'),
          ),
        ],
      ),
    );
  }

  void _showCampusInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Campus Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome to our campus!'),
            const SizedBox(height: 16),
            Text('• Please sign in at Reception'),
            Text('• Visitor badges are required'),
            Text('• Follow all posted guidelines'),
            Text('• Enjoy your visit!'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Got it!')),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Help & Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Need assistance?'),
            const SizedBox(height: 16),
            _buildHelpItem('Reception Desk', 'Ground Floor, Main Building'),
            _buildHelpItem('Emergency', 'Dial 5555'),
            _buildHelpItem('Lost & Found', 'Reception'),
            _buildHelpItem('First Aid', 'Nurse Station, Floor 2'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Close')),
        ],
      ),
    );
  }

  Widget _buildHelpItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Colors.blue),
          const SizedBox(width: 8),
          Text('$title: $value'),
        ],
      ),
    );
  }
}
