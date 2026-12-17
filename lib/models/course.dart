import 'student.dart';

class Course {
  Course({
    required this.id,
    required this.name,
    required this.description,
    required this.credits,
    required this.instructor,
    List<String>? prerequisites,
  }) : prerequisites = prerequisites ?? [];

  final String id;
  final String name;
  final String description;
  final int credits;
  final String instructor;
  final List<String> prerequisites;

  bool hasPrerequisites() => prerequisites.isNotEmpty;

  /// Можна записатися, якщо ще не записаний і здано всі попередні курси.
  bool canStudentEnroll(Student student) {
    if (student.enrolledCourses.contains(id)) return false;
    final passed = student.getPassedCourses();
    return prerequisites.every(passed.contains);
  }

  @override
  String toString() => '$id "$name" ($credits кр.), викладач: $instructor';
}
