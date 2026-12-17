import '../models/student.dart';

/// Читає студентів з простого CSV.
/// Колонки: id,firstName,lastName,birthDate,year,courses,grades,skills
/// Списки всередині клітинки розділені ";", оцінки записані як курс:бал.
class CsvLoader {
  static List<Student> parseStudents(String content) {
    final lines = content
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('#'))
        .toList();
    if (lines.isEmpty) return [];

    final result = <Student>[];
    // перший рядок - заголовок
    for (var i = 1; i < lines.length; i++) {
      final cols = lines[i].split(',');
      if (cols.length < 8) {
        throw FormatException('Рядок ${i + 1}: потрібно 8 колонок, є ${cols.length}');
      }
      final courses = _list(cols[5]);
      final grades = <String, double>{};
      for (final pair in _list(cols[6])) {
        final p = pair.split(':');
        grades[p[0]] = double.parse(p[1]);
      }
      result.add(Student(
        id: cols[0],
        firstName: cols[1],
        lastName: cols[2],
        birthDate: DateTime.parse(cols[3]),
        enrollmentYear: int.parse(cols[4]),
        enrolledCourses: courses,
        grades: grades,
        skills: _list(cols[7]).toSet(),
      ));
    }
    return result;
  }

  static List<String> _list(String cell) =>
      cell.trim().isEmpty ? [] : cell.split(';').map((e) => e.trim()).toList();
}
