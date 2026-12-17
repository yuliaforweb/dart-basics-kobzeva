import 'package:dart_basics_kobzeva/models/course.dart';
import 'package:dart_basics_kobzeva/models/person.dart';
import 'package:dart_basics_kobzeva/models/student.dart';
import 'package:dart_basics_kobzeva/models/university.dart';

void main() {
  print('=== University Management System Demo ===');
  runUniversityDemo();
}

void runUniversityDemo() {
  // 1. університет
  final uni = University(name: 'Поліський національний університет');

  // 2. студенти й викладачі
  uni.addStudent(Student(
    id: 's1',
    firstName: 'Юлія',
    lastName: 'Кобзева',
    birthDate: DateTime(2005, 3, 14),
    enrollmentYear: 2024,
    skills: {'Dart', 'SQL'},
  ));
  uni.addStudent(Student(
    id: 's2',
    firstName: 'Олег',
    lastName: 'Мельник',
    birthDate: DateTime(2004, 11, 2),
    enrollmentYear: 2023,
    skills: {'Python'},
  ));
  uni.addStudent(Student(
    id: 's3',
    firstName: 'Марта',
    lastName: 'Бондар',
    birthDate: DateTime(2005, 7, 21),
    enrollmentYear: 2024,
  ));

  final prof = Professor(
    id: 'p1',
    firstName: 'Ірина',
    lastName: 'Шевчук',
    birthDate: DateTime(1980, 5, 9),
    department: 'Програмної інженерії',
    salary: 32000,
  );
  uni.addProfessor(prof);

  // 3. курси
  uni.addCourse(Course(
      id: 'dart1',
      name: 'Основи Dart',
      description: 'Синтаксис і ООП',
      credits: 4,
      instructor: prof.fullName));
  uni.addCourse(Course(
      id: 'flt1',
      name: 'Flutter',
      description: 'Віджети й навігація',
      credits: 5,
      instructor: prof.fullName,
      prerequisites: ['dart1']));
  uni.addCourse(Course(
      id: 'db1',
      name: 'Бази даних',
      description: 'SQL',
      credits: 4,
      instructor: 'Т. Лисенко'));
  prof.assignCourse('dart1');
  prof.assignCourse('flt1');

  // 4. запис на курси
  for (final id in ['s1', 's2', 's3']) {
    uni.findStudentById(id)!.enrollInCourse('dart1');
  }
  uni.findStudentById('s1')!.enrollInCourse('db1');

  // 5. оцінки
  uni.findStudentById('s1')!
    ..addGrade('dart1', 94)
    ..addGrade('db1', 81);
  uni.findStudentById('s2')!.addGrade('dart1', 55);
  uni.findStudentById('s3')!.addGrade('dart1', 72);

  print('\nСтуденти:');
  for (final s in uni.students) {
    print('  $s');
  }

  print('\nНа курсі dart1: '
      '${uni.getStudentsByCourse('dart1').map((s) => s.fullName).join(', ')}');

  print('\nДоступні для запису на flutter (потрібен здани dart1):');
  for (final s in uni.students) {
    final names = uni.getAvailableCoursesForStudent(s.id).map((c) => c.name);
    print('  ${s.fullName}: ${names.isEmpty ? 'нічого' : names.join(', ')}');
  }

  // обробка помилки: оцінка без запису на курс
  try {
    uni.findStudentById('s2')!.addGrade('db1', 70);
  } on ArgumentError catch (e) {
    print('\nОчікувана помилка: ${e.message}');
  }

  // Видалення (D з CRUD)
  uni.removeStudent('s3');
  print('\nПісля видалення s3 студентів: ${uni.students.length}');

  // поліморфізм: один список, різні ролі
  final people = <Person>[...uni.students, ...uni.professors];
  print('\nПоліморфізм через Person:');
  for (final p in people) {
    print('  ${p.role.padRight(10)} ${p.fullName}, ${p.age} р.');
  }

  // 6. статистика
  print('\nСтатистика: ${uni.generateStatistics()}');
}
