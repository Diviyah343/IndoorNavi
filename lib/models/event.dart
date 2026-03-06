class Event {
  final String id;
  final String title;
  final String description;
  final String venue;
  final DateTime startTime;
  final DateTime endTime;
  final String organizerId;
  final List<String> attendees;
  final bool isPublic;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.venue,
    required this.startTime,
    required this.endTime,
    required this.organizerId,
    this.attendees = const [],
    this.isPublic = true,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      venue: json['venue'] ?? '',
      startTime: DateTime.parse(json['startTime'] ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(json['endTime'] ?? DateTime.now().toIso8601String()),
      organizerId: json['organizerId'] ?? '',
      attendees: List<String>.from(json['attendees'] ?? []),
      isPublic: json['isPublic'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'venue': venue,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'organizerId': organizerId,
      'attendees': attendees,
      'isPublic': isPublic,
    };
  }

  bool get isOngoing {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  bool get isUpcoming {
    return DateTime.now().isBefore(startTime);
  }

  bool get isCompleted {
    return DateTime.now().isAfter(endTime);
  }
}
