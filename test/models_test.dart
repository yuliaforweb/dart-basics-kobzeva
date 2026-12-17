import 'package:dart_basics_kobzeva/models/course.dart';
import 'package:dart_basics_kobzeva/models/person.dart';
import 'package:dart_basics_kobzeva/models/student.dart';
import 'package:dart_basics_kobzeva/models/university.dart';
import 'package:test/test.dart';

Student makeStudent({String id = 's1', DateTime? birth}) => Student(
      id: id,
      firstName: 'Юлія',
      lastName: 'Кобзева',
      birthDate: birth ?? DateTime(2005, 3, 14),
    );

void main() {
  group('yearsBetween', () {
    test('до дня народження ще на рік менше', () {
      expect(yearsBetween(DateTime(2005, 3, 14), DateTime(2026, 3, 13)), 20);
    });

    test('у день народження вже на рік більше', () {
      expect(yearsBetween(DateTime(2005, 3, 14), DateTime(2026, 3, 14)), 21);
    });
  });

  group('Student', () {
    test('fullName і role', () {
      final s = makeStudent();
      expect(s.fullName, 'Кобзева Юлія');
      expect(s.role, 'Student');
    });

    test('gpa без оцінок дорівнює нулю', () {
      expect(makeStudent().gpa, 0);
    });

    test('gpa рахується як середнє', () {
      final s = makeStudent()
        ..enrollInCourse('a')
        ..enrollInCourse('b')
        ..addGrade('a', 90)
        ..addGrade('b', 70);
      expect(s.gpa, 80);
    });

    test('повторний запис не дублює курс', () {
      final s = makeStudent()
        ..enrollInCourse('a')
        ..enrollInCourse('a');
      expect(s.enrolledCourses, ['a']);
    });

    test('оцінка за курс без запису - помилка', () {
      expect(() => makeStudent().addGrade('x', 80), throwsArgumentError);
    });

    test('оцінка поза 0..100 - помилка', () {
      final s = makeStudent()..enrollInCourse('a');
      expect(() => s.addGrade('a', 101), throwsRangeError);
    });

    test('здані курси: оцінка від 60', () {
      final s = makeStudent()
        ..enrollInCourse('a')
        ..enrollInCourse('b')
        ..addGrade('a', 60)
        ..addGrade('b', 59.9);
      expect(s.getPassedCourses(), ['a']);
    });

    test('toJson / fromJson повертають те саме', () {
      final s = makeStudent()
        ..enrollInCourse('a')
        ..addGrade('a', 88.5);
      final copy = Student.fromJson(s.toJson());
      expect(copy.id, s.id);
      expect(copy.birthDate, s.birthDate);
      expect(copy.grades, {'a': 88.5});
      expect(copy.enrolledCourses, ['a']);
    });
  });

  group('Course', () {
    final dart = Course(
        id: 'dart',
        name: 'Dart',
        description: '',
        credits: 3,
        instructor: 'X');
    final flutter = Course(
        id: 'flutter',
        name: 'Flutter',
        description: '',
        credits: 4,
        instructor: 'X',
        prerequisites: ['dart']);

    test('hasPrerequisites', () {
      expect(dart.hasPrerequisites(), isFalse);
      expect(flutter.hasPrerequisites(), isTrue);
    });

    test('без здано dart на flutter не можна', () {
      expect(flutter.canStudentEnroll(makeStudent()), isFalse);
    });

    test('зі здано dart можна', () {
      final s = makeStudent()
        ..enrollInCourse('dart')
        ..addGrade('dart', 75);
      expect(flutter.canStudentEnroll(s), isTrue);
    });

    test('вже записаного вдруге не записуємо', () {
      final s = makeStudent()..enrollInCourse('dart');
      expect(dart.canStudentEnroll(s), isFalse);
    });
  });

  group('University', () {
    late University uni;

    setUp(() {
      uni = University(name: 'Тест');
      uni.addStudent(makeStudent(id: 's1'));
      uni.addStudent(makeStudent(id: 's2'));
      uni.addCourse(Course(
          id: 'c1', name: 'C1', description: '', credits: 2, instructor: 'P'));
    });

    test('дубль id не додається', () {
      expect(() => uni.addStudent(makeStudent(id: 's1')), throwsStateError);
    });

    test('пошук і видалення', () {
      expect(uni.findStudentById('s2'), isNotNull);
      uni.removeStudent('s2');
      expect(uni.findStudentById('s2'), isNull);
    });

    test('студенти за курсом', () {
      uni.findStudentById('s1')!.enrollInCourse('c1');
      expect(uni.getStudentsByCourse('c1').map((s) => s.id), ['s1']);
    });

    test('доступні курси для невідомого студента - порожньо', () {
      expect(uni.getAvailableCoursesForStudent('nope'), isEmpty);
    });

    test('викладачі й курси', () {
      uni.addProfessor(Professor(
        id: 'p1',
        firstName: 'І',
        lastName: 'Ш',
        birthDate: DateTime(1980, 1, 1),
        department: 'ПІ',
        salary: 1,
      ));
      expect(uni.professors.length, 1);
      expect(uni.findCourseById('c1')?.name, 'C1');
      expect(uni.findCourseById('zzz'), isNull);
    });

    test('доступні курси для студента', () {
      final names = uni.getAvailableCoursesForStudent('s1').map((c) => c.id);
      expect(names, ['c1']);
    });

    test('статистика', () {
      final st = uni.generateStatistics();
      expect(st['students'], 2);
      expect(st['courses'], 1);
      expect(st['averageGpa'], 0.0);
    });
  });

  group('Professor', () {
    test('role і підвищення зарплати', () {
      final p = Professor(
        id: 'p1',
        firstName: 'І',
        lastName: 'Ш',
        birthDate: DateTime(1980, 1, 1),
        department: 'ПІ',
        salary: 1000,
      );
      expect(p.role, 'Professor');
      expect(p.withRaise(10).salary, closeTo(1100, 1e-9));
    });

    test('fullName, age і призначення курсу', () {
      final p = Professor(
        id: 'p1',
        firstName: 'Ірина',
        lastName: 'Шевчук',
        birthDate: DateTime(1980, 1, 1),
        department: 'ПІ',
        salary: 1000,
      );
      p.assignCourse('c1');
      p.assignCourse('c1');
      expect(p.fullName, 'Шевчук Ірина');
      expect(p.age, greaterThan(40));
      expect(p.taughtCourses, ['c1']);
      expect(p.toString(), contains('Шевчук'));
    });
  });
}
