import 'package:dart_basics_kobzeva/models/course.dart';
import 'package:dart_basics_kobzeva/models/student.dart';
import 'package:dart_basics_kobzeva/models/university.dart';
import 'package:dart_basics_kobzeva/utils/calculator.dart';
import 'package:dart_basics_kobzeva/utils/csv_loader.dart';
import 'package:dart_basics_kobzeva/utils/data_processor.dart';
import 'package:dart_basics_kobzeva/utils/text_analyzer.dart';
import 'package:test/test.dart';

Student st(String id, int year,
    {List<String> courses = const [],
    Map<String, double> grades = const {},
    Set<String> skills = const {}}) {
  return Student(
    id: id,
    firstName: 'Ім$id',
    lastName: 'Пр$id',
    birthDate: DateTime(2005, 1, 1),
    enrollmentYear: year,
    enrolledCourses: [...courses],
    grades: {...grades},
    skills: {...skills},
  );
}

void main() {
  group('Calculator', () {
    const calc = Calculator();

    test('основні операції', () {
      expect(calc.add(2, 3), 5);
      expect(calc.subtract(2, 3), -1);
      expect(calc.multiply(4, 2.5), 10);
      expect(calc.divide(9, 3), 3);
      expect(calc.power(2, 10), 1024);
      expect(calc.percentOf(15, 200), 30);
    });

    test('ділення на нуль', () {
      expect(() => calc.divide(1, 0), throwsArgumentError);
    });

    test('корінь з від\'ємного', () {
      expect(() => calc.sqrt(-4), throwsArgumentError);
      expect(calc.sqrt(49), 7);
    });

    test('evaluate', () {
      expect(calc.evaluate('2 + 3'), 5);
      expect(calc.evaluate('  10   /  4 '), 2.5);
      expect(() => calc.evaluate('2 +'), throwsFormatException);
      expect(() => calc.evaluate('2 % 3'), throwsFormatException);
    });
  });

  group('TextAnalyzer', () {
    test('порожній текст', () {
      final r = TextAnalyzer.analyze('');
      expect(r.words, 0);
      expect(r.sentences, 0);
      expect(r.longestWord, '');
    });

    test('слова, речення, найчастіші', () {
      final r = TextAnalyzer.analyze('Кіт їсть. Кіт спить! Пес гавкає?');
      expect(r.words, 6);
      expect(r.sentences, 3);
      expect(r.topWords.keys.first, 'кіт');
      expect(r.topWords['кіт'], 2);
    });

    test('слово через дефіс - одне слово', () {
      expect(TextAnalyzer.tokenize('кому-небудь - так'), ['кому-небудь', 'так']);
    });
  });

  group('DataProcessor', () {
    final students = [
      st('1', 2024,
          courses: ['a', 'b'],
          grades: {'a': 90, 'b': 70},
          skills: {'Dart', 'SQL'}),
      st('2', 2024, courses: ['a'], grades: {'a': 50}, skills: {'Dart'}),
      st('3', 2023, courses: ['a', 'c'], grades: {'a': 100}),
    ];

    test('парні числа', () {
      expect(DataProcessor.filterEvenNumbers([1, 2, 3, 4, 5, 6]), [2, 4, 6]);
      expect(DataProcessor.filterEvenNumbers([]), isEmpty);
    });

    test('підрахунок слів ігнорує регістр і розділові знаки', () {
      expect(DataProcessor.countWords('Привіт, привіт! Світ.'),
          {'привіт': 2, 'світ': 1});
    });

    test('сортування за GPA', () {
      final ids = DataProcessor.sortStudentsByGPA(students).map((r) => r['id']);
      expect(ids, ['3', '1', '2']);
    });

    test('унікальні навички', () {
      expect(DataProcessor.getUniqueSkills(students), {'Dart', 'SQL'});
    });

    test('спільні курси', () {
      expect(DataProcessor.findCommonCourses(students), {'a'});
      expect(DataProcessor.findCommonCourses([]), isEmpty);
    });

    test('групування за роком', () {
      final g = DataProcessor.groupStudentsByYear(students);
      expect(g.keys, containsAll(['2023', '2024']));
      expect(g['2024']!.length, 2);
    });

    test('середні за курсами', () {
      final avg = DataProcessor.calculateAverageGradesByCourse(students);
      expect(avg['a'], 80);
      expect(avg['b'], 70);
      expect(avg.containsKey('c'), isFalse);
    });

    test('generateReport', () {
      final uni = University(name: 'T', students: [...students]);
      uni.addCourse(Course(
          id: 'a', name: 'A', description: '', credits: 1, instructor: 'x'));
      final report = DataProcessor.generateReport(uni);
      expect(report.single['enrolled'], 3);
      expect(report.single['failed'], 1);
      expect(report.single['averageGrade'], 80.0);
    });
  });

  group('CsvLoader', () {
    const csv = '''
id,firstName,lastName,birthDate,year,courses,grades,skills
x1,Ім,Пр,2005-01-02,2024,a;b,a:80;b:65.5,Dart;Git
x2,Ім2,Пр2,2004-05-06,2023,,,
''';

    test('розбирає рядки', () {
      final list = CsvLoader.parseStudents(csv);
      expect(list.length, 2);
      expect(list[0].enrolledCourses, ['a', 'b']);
      expect(list[0].grades['b'], 65.5);
      expect(list[0].skills, {'Dart', 'Git'});
      expect(list[1].enrolledCourses, isEmpty);
    });

    test('мало колонок - помилка', () {
      expect(() => CsvLoader.parseStudents('h\nx,y'), throwsFormatException);
    });

    test('порожній файл', () {
      expect(CsvLoader.parseStudents(''), isEmpty);
    });
  });
}
