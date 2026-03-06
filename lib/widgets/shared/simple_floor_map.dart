import 'package:flutter/material.dart';
import '../../models/room.dart';
import '../../models/user_model.dart';

class SimpleFloorMap extends StatelessWidget {
  final List<Room> rooms;
  final User? currentUser;
  final Room? selectedRoom;
  final Function(Room)? onRoomTap;
  final bool showNavigation;

  const SimpleFloorMap({
    super.key,
    required this.rooms,
    this.currentUser,
    this.selectedRoom,
    this.onRoomTap,
    this.showNavigation = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[50],
      ),
      child: Stack(
        children: [
          // Grid background
          CustomPaint(
            size: const Size(double.infinity, 350),
            painter: SimpleGridPainter(),
          ),
          
          // Rooms
          ...rooms.map((room) => _buildRoomWidget(context, room)),
          
          // Current user indicator
          if (currentUser != null && currentUser!.roomNumber != null)
            Positioned(
              left: 180,
              top: 160,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.8),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          
          // Legend
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLegendItem('Classroom', Colors.green[200]!),
                  _buildLegendItem('Lab', Colors.blue[200]!),
                  _buildLegendItem('Office', Colors.orange[200]!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomWidget(BuildContext context, Room room) {
    final isSelected = selectedRoom?.id == room.id;
    final isCurrentUserLocation = currentUser?.roomNumber == room.number;
    
    // Simplified positioning
    double left, top;
    switch (room.id) {
      case '1':
        left = 50;
        top = 50;
        break;
      case '2':
        left = 150;
        top = 80;
        break;
      case '3':
        left = 250;
        top = 120;
        break;
      case '4':
        left = 100;
        top = 200;
        break;
      default:
        left = (room.x * 3).toDouble();
        top = (room.y * 2).toDouble();
    }

    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onTap: onRoomTap != null ? () => onRoomTap!(room) : null,
        child: Container(
          width: 50,
          height: 35,
          decoration: BoxDecoration(
            color: _getRoomColor(room, isSelected, isCurrentUserLocation),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey[600]!,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              room.number,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: isSelected || isCurrentUserLocation
                    ? Colors.white
                    : Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getRoomColor(Room room, bool isSelected, bool isCurrentUserLocation) {
    if (isSelected || isCurrentUserLocation) {
      return Colors.blue;
    }
    
    switch (room.type.toLowerCase()) {
      case 'classroom':
        return Colors.green[200]!;
      case 'lab':
        return Colors.blue[200]!;
      case 'office':
        return Colors.orange[200]!;
      default:
        return Colors.grey[200]!;
    }
  }

  Widget _buildLegendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.grey[600]!),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 9, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}

class SimpleGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = 0.5;

    // Draw fewer grid lines for better performance
    const step = 50.0;
    
    // Draw vertical lines
    for (double i = 0; i <= size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }

    // Draw horizontal lines
    for (double i = 0; i <= size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
