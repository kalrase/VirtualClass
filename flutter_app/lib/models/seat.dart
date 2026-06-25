class Seat {
  final int seatNumber;
  final int studentId;
  final String studentName;
  final String? studentAvatar;
  final DateTime? joinedAt;

  Seat({
    required this.seatNumber,
    required this.studentId,
    required this.studentName,
    this.studentAvatar,
    this.joinedAt,
  });

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      seatNumber: json['seat_number'],
      studentId: json['id'],
      studentName: json['name'],
      studentAvatar: json['avatar'],
      joinedAt: json['joined_at'] != null
          ? DateTime.parse(json['joined_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'seat_number': seatNumber,
      'id': studentId,
      'name': studentName,
      'avatar': studentAvatar,
      'joined_at': joinedAt?.toIso8601String(),
    };
  }
}
