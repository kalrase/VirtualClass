class Student {
  final int id;
  final String studentId;
  final String name;
  final String? avatar;
  final DateTime? createdAt;

  Student({
    required this.id,
    required this.studentId,
    required this.name,
    this.avatar,
    this.createdAt,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      studentId: json['student_id'],
      name: json['name'],
      avatar: json['avatar'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'name': name,
      'avatar': avatar,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
