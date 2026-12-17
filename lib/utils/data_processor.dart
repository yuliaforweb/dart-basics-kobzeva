import '../models/student.dart';
import '../models/university.dart';

class DataProcessor {
  // ---------- Lists ----------

  static List<int> filterEvenNumbers(List<int> numbers) =>
      numbers.where((n) => n.isEven).toList();

  /// Рахує слова без урахування регістру й розділових знаків.
  static Map<String, int> countWords(String text) {
    final counts = <String, int>{};
    final words = RegExp(r"[\p{L}\p{N}]+", unicode: true)
        .allMatches(text.toLowerCase())
        .map((m) => m.group(0)!);
    for (final w in words) {
      counts.update(w, (c) => c + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  /// Студенти від найвищого GPA до найнижчого.
  static List<Map<String, dynamic>> sortStudentsByGPA(List<Student> students) {
    final sorted = [...students]..sort((a, b) => b.gpa.compareTo(a.gpa));
    return [
      for (final s in sorted)
        {'id': s.id, 'name': s.fullName, 'gpa': double.parse(s.gpa.toStringAsFixed(2))},
    ];
  }

  // ---------- Sets ----------

  static Set<String> getUniqueSkills(List<Student> students) =>
      {for (final s in students) ...s.skills};

  /// Курси, на які записані всі студенти зі списку (перетин множин).
  static Set<String> findCommonCourses(List<Student> students) {
    if (students.isEmpty) return {};
    var common = students.first.enrolledCourses.toSet();
    for (final s in students.skip(1)) {
      common = common.intersection(s.enrolledCourses.toSet());
    }
    return common;
  }

  // ---------- Maps ----------

  static Map<String, List<Student>> groupStudentsByYear(List<Student> students) {
    final groups = <String, List<Student>>{};
    for (final s in students) {
      groups.putIfAbsent('${s.enrollmentYear}', () => []).add(s);
    }
    return groups;
  }

  static Map<String, double> calculateAverageGradesByCourse(
      List<Student> students) {
    final sums = <String, double>{};
    final counts = <String, int>{};
    for (final s in students) {
      s.grades.forEach((course, grade) {
        sums[course] = (sums[course] ?? 0) + grade;
        counts[course] = (counts[course] ?? 0) + 1;
      });
    }
    return {
      for (final course in sums.keys)
        course: double.parse((sums[course]! / counts[course]!).toStringAsFixed(2)),
    };
  }

  // ---------- Складніше ----------

  /// Звіт по кожному курсу: скільки студентів, середній бал, скільки не склали.
  static List<Map<String, dynamic>> generateReport(University university) {
    final report = <Map<String, dynamic>>[];
    for (final course in university.courses) {
      final enrolled = university.getStudentsByCourse(course.id);
      final grades = [
        for (final s in enrolled)
          if (s.grades.containsKey(course.id)) s.grades[course.id]!,
      ];
      final avg = grades.isEmpty
          ? 0.0
          : grades.reduce((a, b) => a + b) / grades.length;
      report.add({
        'course': course.name,
        'enrolled': enrolled.length,
        'graded': grades.length,
        'averageGrade': double.parse(avg.toStringAsFixed(2)),
        'failed': grades.where((g) => g < 60).length,
      });
    }
    report.sort((a, b) =>
        (b['averageGrade'] as double).compareTo(a['averageGrade'] as double));
    return report;
  }
}
