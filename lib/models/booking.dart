class Booking {
  final int id;
  final String roomName;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final String? userName;
  final int? userId;

  Booking({
    required this.id,
    required this.roomName,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.userName,
    this.userId,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] ?? 0,
      roomName: json['roomName'] ?? '',
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      status: json['status'] ?? 'pending',
      userName: json['user']?['name'],
      userId: json['userId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomName': roomName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'status': status,
      'userId': userId,
    };
  }
}
