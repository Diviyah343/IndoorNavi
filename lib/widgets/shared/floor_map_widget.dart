import 'package:flutter/material.dart';
import '../../models/room.dart';
import '../../models/user_model.dart';
import '../../utils/debouncer.dart';

class FloorMapWidget extends StatefulWidget {
  final List<Room> rooms;
  final User? currentUser;
  final Room? selectedRoom;
  final Function(Room)? onRoomTap;
  final bool showNavigation;
  final bool interactive;

  const FloorMapWidget({
    super.key,
    required this.rooms,
    this.currentUser,
    this.selectedRoom,
    this.onRoomTap,
    this.showNavigation = false,
    this.interactive = true,
  });

  @override
  State<FloorMapWidget> createState() => _FloorMapWidgetState();
}

class _FloorMapWidgetState extends State<FloorMapWidget> {
  Room? _hoveredRoom;
  final _debouncer = Debouncer(milliseconds: 100);

  @override
  void dispose() {
    _debouncer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[50],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                // Background grid
                CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: GridPainter(),
                ),
                
                // Floor layout
                CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: FloorLayoutPainter(),
                ),
                
                // Rooms
                ...widget.rooms.map((room) {
                  final isSelected = widget.selectedRoom?.id == room.id;
                  final isHovered = _hoveredRoom?.id == room.id;
                  final isCurrentUserLocation = widget.currentUser?.roomNumber == room.number;
                  
                  return Positioned(
                    left: (room.x / 100) * constraints.maxWidth - 30,
                    top: (room.y / 100) * constraints.maxHeight - 20,
                    child: MouseRegion(
                      onEnter: (_) => _debouncer.run(() {
                        setState(() {
                          _hoveredRoom = room;
                        });
                      }),
                      onExit: (_) => _debouncer.run(() {
                        setState(() {
                          _hoveredRoom = null;
                        });
                      }),
                      child: GestureDetector(
                        onTap: widget.interactive && widget.onRoomTap != null
                            ? () => widget.onRoomTap!(room)
                            : null,
                        child: Container(
                          width: 60,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _getRoomColor(room, isSelected, isCurrentUserLocation),
                            border: Border.all(
                              color: isSelected ? Colors.blue : Colors.grey[600]!,
                              width: isSelected ? 3 : 1,
                            ),
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: isHovered
                                ? [BoxShadow(color: Colors.black26, blurRadius: 4)]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              room.number,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isSelected || isCurrentUserLocation
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                
                // Current user indicator
                if (widget.currentUser != null && widget.currentUser!.roomNumber != null)
                  Positioned(
                    left: (50 / 100) * constraints.maxWidth - 15,
                    top: (50 / 100) * constraints.maxHeight - 15,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.8),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                
                // Navigation path (placeholder)
                if (widget.showNavigation && widget.selectedRoom != null)
                  CustomPaint(
                    size: Size(constraints.maxWidth, constraints.maxHeight),
                    painter: NavigationPathPainter(
                      start: const Offset(50, 50),
                      end: Offset(
                        (widget.selectedRoom!.x / 100) * constraints.maxWidth,
                        (widget.selectedRoom!.y / 100) * constraints.maxHeight,
                      ),
                    ),
                  ),
                
                // Room info tooltip
                if (_hoveredRoom != null)
                  Positioned(
                    left: (_hoveredRoom!.x / 100) * constraints.maxWidth + 40,
                    top: (_hoveredRoom!.y / 100) * constraints.maxHeight,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _hoveredRoom!.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Room ${_hoveredRoom!.number}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          if (_hoveredRoom!.capacity > 0)
                            Text(
                              'Capacity: ${_hoveredRoom!.capacity}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                        ],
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
                        if (widget.currentUser != null)
                          _buildLegendItem('You', Colors.blue),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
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
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.grey[600]!),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[200]!
      ..strokeWidth = 0.5;

    // Draw vertical lines
    for (double i = 0; i <= size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }

    // Draw horizontal lines
    for (double i = 0; i <= size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FloorLayoutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 2;

    // Draw outer walls
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Draw some interior walls (example layout)
    // Horizontal corridor
    canvas.drawLine(
      Offset(0, size.height * 0.4),
      Offset(size.width, size.height * 0.4),
      paint,
    );
    
    // Vertical corridors
    canvas.drawLine(
      Offset(size.width * 0.3, 0),
      Offset(size.width * 0.3, size.height * 0.4),
      paint,
    );
    
    canvas.drawLine(
      Offset(size.width * 0.7, 0),
      Offset(size.width * 0.7, size.height * 0.4),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NavigationPathPainter extends CustomPainter {
  final Offset start;
  final Offset end;

  NavigationPathPainter({required this.start, required this.end});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Draw a simple path (in real app, this would be calculated pathfinding)
    final path = Path();
    path.moveTo(start.dx, start.dy);
    
    // Simple L-shaped path for demo
    if ((end.dx - start.dx).abs() > (end.dy - start.dy).abs()) {
      path.lineTo(end.dx, start.dy);
      path.lineTo(end.dx, end.dy);
    } else {
      path.lineTo(start.dx, end.dy);
      path.lineTo(end.dx, end.dy);
    }
    
    canvas.drawPath(path, paint);

    // Draw arrow at end
    _drawArrow(canvas, end);
  }

  void _drawArrow(Canvas canvas, Offset position) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2;

    const arrowSize = 10.0;
    canvas.drawPath(
      Path()
        ..moveTo(position.dx, position.dy)
        ..lineTo(position.dx - arrowSize, position.dy - arrowSize)
        ..lineTo(position.dx - arrowSize, position.dy + arrowSize)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
