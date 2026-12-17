import 'course.dart';
import 'person.dart';
import 'student.dart';

class Professor extends Person {
  Professor({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.birthDate,
    required this.department,
    required this.salary,
    List<String>? taughtCourses,
  }) : taughtCourses = taughtCourses ?? [];

  final String department;
  final List<String> taughtCourses;
  final double salary;

  @override
  String get fullName => '$lastName $firstName';

  @override
  int get age => yearsBetween(birthDate, DateTime.now());

  @override
  String get role => 'Professor';

  void assignCourse(String courseId) {
    if (!taughtCourses.contains(courseId)) taughtCourses.add(courseId);
  }

  /// Підвищення зарплати на відсоток, повертає нову суму.
  /// Поле final, тому створюємо копію з новою зарплатою.
  Professor withRaise(double percent) => Professor(
        id: id,
        firstName: firstName,
        lastName: lastName,
        birthDate: birthDate,
        department: department,
        salary: salary * (1 + percent / 100),
        taughtCourses: List.of(taughtCourses),
      );

  @override
  String toString() => 'Professor($id, $fullName, кафедра: $department)';
}

class University {
  University({
    required this.name,
    List<Student>? students,
    List<Professor>? professors,
    List<Course>? courses,
  })  : students = students ?? [],
        professors = professors ?? [],
        courses = courses ?? [];

  final String name;
  final List<Student> students;
  final List<Professor> professors;
  final List<Course> courses;

  void addStudent(Student student) {
    if (findStudentById(student.id) != null) {
      throw StateError('Студент з id ${student.id} уже є');
    }
    students.add(student);
  }

  void removeStudent(String studentId) {
    students.removeWhere((s) => s.id == studentId);
  }

  Student? findStudentById(String id) {
    for (final s in students) {
      if (s.id == id) return s;
    }
    return null;
  }

  void addProfessor(Professor p) => professors.add(p);

  void addCourse(Course c) => courses.add(c);

  Course? findCourseById(String id) {
    for (final c in courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Student> getStudentsByCourse(String courseId) =>
      students.where((s) => s.enrolledCourses.contains(courseId)).toList();

  List<Course> getAvailableCoursesForStudent(String studentId) {
    final student = findStudentById(studentId);
    if (student == null) return [];
    return courses.where((c) => c.canStudentEnroll(student)).toList();
  }

  Map<String, dynamic> generateStatistics() {
    final gpas = students.map((s) => s.gpa).where((g) => g > 0).toList();
    final avg =
        gpas.isEmpty ? 0.0 : gpas.reduce((a, b) => a + b) / gpas.length;
    return {
      'students': students.length,
      'professors': professors.length,
      'courses': courses.length,
      'averageGpa': double.parse(avg.toStringAsFixed(2)),
      'enrollments':
          students.fold<int>(0, (sum, s) => sum + s.enrolledCourses.length),
    };
  }
}
