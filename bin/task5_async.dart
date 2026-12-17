import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_basics_kobzeva/models/student.dart';
import 'package:dart_basics_kobzeva/utils/csv_loader.dart';

void main() async {
  print('=== Dart Async Programming Demo ===');

  await demonstrateFutures();
  await demonstrateStreams();
  await demonstrateFileOperations();
}

List<Student> get _source =>
    CsvLoader.parseStudents(File('data/students.csv').readAsStringSync());

/// "API-запит": чекає і повертає JSON одного студента.
Future<String> fetchStudentData(String studentId,
    {Duration delay = const Duration(milliseconds: 500)}) async {
  await Future.delayed(delay);
  final found = _source.where((s) => s.id == studentId);
  if (found.isEmpty) {
    throw StateError('Студента $studentId не знайдено');
  }
  return jsonEncode(found.first.toJson());
}

Future<List<Student>> loadStudentsFromFile(String filename) async {
  final text = await File(filename).readAsString();
  final list = jsonDecode(text) as List<dynamic>;
  return [for (final j in list) Student.fromJson(j as Map<String, dynamic>)];
}

Future<void> saveStudentsToFile(List<Student> students, String filename) async {
  final file = File(filename);
  await file.parent.create(recursive: true);
  const encoder = JsonEncoder.withIndent('  ');
  await file.writeAsString(encoder.convert(students.map((s) => s.toJson()).toList()));
}

Stream<Student> studentStream() async* {
  for (final s in _source) {
    await Future.delayed(const Duration(milliseconds: 150));
    yield s;
  }
}

Future<void> demonstrateFutures() async {
  print('\n--- Futures ---');
  final ids = ['s01', 's02', 's03', 's04', 's05'];

  // послідовно
  var sw = Stopwatch()..start();
  for (final id in ids) {
    await fetchStudentData(id);
  }
  sw.stop();
  final sequentialMs = sw.elapsedMilliseconds;
  print('Послідовно ${ids.length} запитів: $sequentialMs мс');

  // паралельно
  sw = Stopwatch()..start();
  final results = await Future.wait(ids.map(fetchStudentData));
  sw.stop();
  final parallelMs = sw.elapsedMilliseconds;
  print('Future.wait: $parallelMs мс (отримано ${results.length} відповідей)');
  print('Прискорення: ${(sequentialMs / parallelMs).toStringAsFixed(1)}x');

  // помилка
  try {
    await fetchStudentData('s99');
  } on StateError catch (e) {
    print('Обробили помилку: ${e.message}');
  }

  // Future.wait з eagerError: false збирає все, помилку кидає наприкінці
  try {
    await Future.wait([fetchStudentData('s01'), fetchStudentData('nope')]);
  } on StateError catch (e) {
    print('Future.wait впав через один запит: ${e.message}');
  }

  // timeout
  try {
    await fetchStudentData('s01', delay: const Duration(seconds: 2))
        .timeout(const Duration(milliseconds: 700));
  } on TimeoutException {
    print('Timeout: сервер відповідав довше 700 мс');
  }
}

Future<void> demonstrateStreams() async {
  print('\n--- Streams ---');

  final names = studentStream().map((s) => s.fullName).take(3);
  await for (final name in names) {
    print('  await for: $name');
  }

  // listen + where + transform
  final done = Completer<void>();
  var count = 0;
  studentStream().where((s) => s.gpa >= 80).listen(
    (s) {
      count++;
      print('  listen: ${s.fullName} (${s.gpa.toStringAsFixed(1)})');
    },
    onDone: () {
      print('  відмінників (GPA >= 80): $count');
      done.complete();
    },
  );
  await done.future;

  final total = await studentStream().length;
  print('  всього у потоці: $total');
}

Future<void> demonstrateFileOperations() async {
  print('\n--- Робота з файлами ---');
  const path = 'output/students.json';

  await saveStudentsToFile(_source, path);
  print('Записано: $path');

  final loaded = await loadStudentsFromFile(path);
  print('Прочитано студентів: ${loaded.length}');

  final avg = loaded.map((s) => s.gpa).reduce((a, b) => a + b) / loaded.length;
  final summary = {
    'count': loaded.length,
    'averageGpa': double.parse(avg.toStringAsFixed(2)),
    'best': (loaded.toList()..sort((a, b) => b.gpa.compareTo(a.gpa))).first.fullName,
  };
  await File('output/summary.json').writeAsString(jsonEncode(summary));
  print('Підсумок збережено: $summary');

  try {
    await loadStudentsFromFile('output/nothing.json');
  } on PathNotFoundException {
    print('Файлу немає - упіймали PathNotFoundException');
  } on FileSystemException catch (e) {
    print('Помилка файлу: ${e.message}');
  }
}
