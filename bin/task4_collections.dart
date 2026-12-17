import 'dart:convert';
import 'dart:io';

import 'package:dart_basics_kobzeva/models/course.dart';
import 'package:dart_basics_kobzeva/models/university.dart';
import 'package:dart_basics_kobzeva/utils/csv_loader.dart';
import 'package:dart_basics_kobzeva/utils/data_processor.dart';

void main() {
  print('=== Dart Collections & Data Processing Demo ===');

  demonstrateLists();
  demonstrateSets();
  demonstrateMaps();
  demonstrateAdvancedOperations();
}

final _students = CsvLoader.parseStudents(File('data/students.csv').readAsStringSync());

void demonstrateLists() {
  print('\n--- Lists ---');
  final nums = List<int>.generate(12, (i) => i + 1);
  print('парні: ${DataProcessor.filterEvenNumbers(nums)}');
  print('сума: ${nums.reduce((a, b) => a + b)}, '
      'сума квадратів fold: ${nums.fold<int>(0, (s, n) => s + n * n)}');
  print('перші 3 за спаданням: ${(nums.toList()..sort((a, b) => b.compareTo(a))).take(3).toList()}');

  print('\nТоп студентів за GPA:');
  for (final row in DataProcessor.sortStudentsByGPA(_students).take(5)) {
    print('  ${row['name']}: ${row['gpa']}');
  }

  print('\nКількість слів:');
  print(DataProcessor.countWords('Dart любить Dart, а Flutter любить Dart'));
}

void demonstrateSets() {
  print('\n--- Sets ---');
  print('Унікальні навички: ${DataProcessor.getUniqueSkills(_students).toList()..sort()}');

  final dart = _students.where((s) => s.skills.contains('Dart')).map((s) => s.id).toSet();
  final sql = _students.where((s) => s.skills.contains('SQL')).map((s) => s.id).toSet();
  print('знають Dart: $dart');
  print('знають SQL: $sql');
  print('union: ${dart.union(sql)}');
  print('intersection: ${dart.intersection(sql)}');
  print('тільки Dart (difference): ${dart.difference(sql)}');

  print('Спільні курси всіх студентів: ${DataProcessor.findCommonCourses(_students)}');
  print('Спільні курси перших двох: ${DataProcessor.findCommonCourses(_students.take(2).toList())}');
}

void demonstrateMaps() {
  print('\n--- Maps ---');
  final groups = DataProcessor.groupStudentsByYear(_students);
  groups.forEach((year, list) {
    print('$year: ${list.map((s) => s.lastName).join(', ')}');
  });

  print('\nСередній бал за курсами: '
      '${DataProcessor.calculateAverageGradesByCourse(_students)}');

  // перетворення Map: відсортувати за значенням
  final avg = DataProcessor.calculateAverageGradesByCourse(_students);
  final byValue = avg.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  print('Найвищий середній: ${byValue.first.key} (${byValue.first.value})');
}

University _buildUniversity() {
  final uni = University(name: 'Поліський національний університет');
  uni.students.addAll(_students);
  for (final c in [
    ['dart1', 'Основи Dart', 4],
    ['flt1', 'Flutter', 5],
    ['db1', 'Бази даних', 4],
    ['net1', 'Мережі', 3],
  ]) {
    uni.addCourse(Course(
      id: c[0] as String,
      name: c[1] as String,
      description: '',
      credits: c[2] as int,
      instructor: 'викладач',
    ));
  }
  return uni;
}

void demonstrateAdvancedOperations() {
  print('\n--- Складніша обробка ---');
  final uni = _buildUniversity();
  final report = DataProcessor.generateReport(uni);
  for (final row in report) {
    print('  $row');
  }

  // вкладені колекції: курс -> (рік -> середній бал)
  final nested = <String, Map<String, List<double>>>{};
  for (final s in _students) {
    s.grades.forEach((course, g) {
      nested
          .putIfAbsent(course, () => {})
          .putIfAbsent('${s.enrollmentYear}', () => [])
          .add(g);
    });
  }
  print('\nКурс -> рік -> оцінки: $nested');

  // власне сортування: спершу за роком, потім за GPA
  final custom = [..._students]..sort((a, b) {
      final y = a.enrollmentYear.compareTo(b.enrollmentYear);
      return y != 0 ? y : b.gpa.compareTo(a.gpa);
    });
  print('\nЗа роком, потім за GPA:');
  for (final s in custom) {
    print('  ${s.enrollmentYear} ${s.fullName.padRight(18)} ${s.gpa.toStringAsFixed(1)}');
  }

  // результат у файл
  final out = Directory('output')..createSync();
  final file = File('${out.path}/report.json');
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
    'statistics': uni.generateStatistics(),
    'courses': report,
    'ranking': DataProcessor.sortStudentsByGPA(_students),
  }));
  print('\nЗвіт збережено: ${file.path}');
}
