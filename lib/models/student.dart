import 'person.dart';

class Student extends Person {
  Student({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.birthDate,
    this.enrollmentYear = 2024,
    List<String>? enrolledCourses,
    Map<String, double>? grades,
    Set<String>? skills,
  })  : enrolledCourses = enrolledCourses ?? [],
        grades = grades ?? {},
        skills = skills ?? {};

  /// Рік вступу, за ним групуємо студентів.
  final int enrollmentYear;
  final List<String> enrolledCourses;
  final Map<String, double> grades;
  final Set<String> skills;

  @override
  String get fullName => '$lastName $firstName';

  @override
  int get age => yearsBetween(birthDate, DateTime.now());

  @override
  String get role => 'Student';

  /// Середній бал за всіма виставленими оцінками. Без оцінок - 0.
  double get gpa {
    if (grades.isEmpty) return 0;
    final sum = grades.values.fold<double>(0, (a, b) => a + b);
    return sum / grades.length;
  }

  void enrollInCourse(String courseId) {
    if (!enrolledCourses.contains(courseId)) {
      enrolledCourses.add(courseId);
    }
  }

  void addGrade(String courseId, double grade) {
    if (!enrolledCourses.contains(courseId)) {
      throw ArgumentError('$fullName не записаний на курс $courseId');
    }
    if (grade < 0 || grade > 100) {
      throw RangeError.range(grade.round(), 0, 100, 'grade');
    }
    grades[courseId] = grade;
  }

  List<String> getPassedCourses() => [
        for (final e in grades.entries)
          if (e.value >= 60) e.key,
      ];

  @override
  String toString() =>
      'Student($id, $fullName, GPA ${gpa.toStringAsFixed(1)}, курсів: ${enrolledCourses.length})';

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'birthDate': birthDate.toIso8601String(),
        'enrollmentYear': enrollmentYear,
        'enrolledCourses': enrolledCourses,
        'grades': grades,
        'skills': skills.toList()..sort(),
      };

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      enrollmentYear: (json['enrollmentYear'] as num?)?.toInt() ?? 2024,
      enrolledCourses:
          List<String>.from(json['enrolledCourses'] as List? ?? const []),
      grades: (json['grades'] as Map? ?? const {})
          .map((k, v) => MapEntry(k as String, (v as num).toDouble())),
      skills: Set<String>.from(json['skills'] as List? ?? const []),
    );
  }
}
