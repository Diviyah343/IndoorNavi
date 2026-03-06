class Room {
  final String id;
  final String name;
  final String number;
  final String floor;
  final String building;
  final double x;
  final double y;
  final String type;
  final int capacity;

  Room({
    required this.id,
    required this.name,
    required this.number,
    required this.floor,
    required this.building,
    required this.x,
    required this.y,
    this.type = 'classroom',
    this.capacity = 30,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      number: json['number'] ?? '',
      floor: json['floor'] ?? '',
      building: json['building'] ?? '',
      x: (json['x'] ?? 0.0).toDouble(),
      y: (json['y'] ?? 0.0).toDouble(),
      type: json['type'] ?? 'classroom',
      capacity: json['capacity'] ?? 30,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'number': number,
      'floor': floor,
      'building': building,
      'x': x,
      'y': y,
      'type': type,
      'capacity': capacity,
    };
  }
}
