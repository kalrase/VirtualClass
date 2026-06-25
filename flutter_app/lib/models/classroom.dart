class Classroom {
  final int id;
  final String name;
  final String status;
  final DateTime? createdAt;
  final DateTime? endedAt;

  Classroom({
    required this.id,
    required this.name,
    required this.status,
    this.createdAt,
    this.endedAt,
  });

  factory Classroom.fromJson(Map<String, dynamic> json) {
    return Classroom(
      id: json['id'],
      name: json['name'],
      status: json['status'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
    };
  }
}
