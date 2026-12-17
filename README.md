# dart-basics-kobzeva

Практична 4 з «Програмування для мобільних платформ» (Основи мови Dart). Консольні програми на Dart без Flutter: типи й функції, невелика система управління університетом, робота з колекціями та асинхронний код з файлами.

## Що потрібно

Dart SDK 3.0 або новіший (перевіряла на 3.14). Встановити можна окремо з [dart.dev/get-dart](https://dart.dev/get-dart), а в Flutter він уже лежить у `flutter/bin/cache/dart-sdk`.

```
dart --version
git clone <посилання на репозиторій>
cd dart-basics-kobzeva
dart pub get
```

## Запуск завдань

| Завдання | Команда | Що всередині |
|---|---|---|
| 1 | `dart run bin/task1_variables.dart` | типи, рядки, колекції, null safety, калькулятор |
| 2 | `dart run bin/task2_functions.dart` | параметри, замикання, map/where/fold, рекурсія, аналізатор тексту |
| 3 | `dart run bin/task3_classes.dart` | університет: студенти, викладач, курси, статистика |
| 4 | `dart run bin/task4_collections.dart` | обробка `data/students.csv`, звіт у `output/report.json` |
| 5 | `dart run bin/task5_async.dart` | Future, Stream, читання й запис JSON |

Запускати з кореня проєкту, бо task4 і task5 читають `data/students.csv` за відносним шляхом.
Вивід кожної програми, як вона відпрацювала в мене, лежить у `docs/output/`.

## Структура

```
bin/    п'ять програм
lib/models/   Person, Student, Course, Professor, University
lib/utils/    Calculator, TextAnalyzer, DataProcessor, CsvLoader
test/   models_test.dart, utils_test.dart
data/   students.csv
output/ результати обробки (JSON)
docs/   вивід програм, покриття, UML
```

Від ТЗ відрізняються дрібниці. `Student` наслідується від `Person` (щоб показати поліморфізм на одному списку), а `Person` лежить окремо в `person.dart`, щоб не було циклічного імпорту зі `student.dart`. До студента додала `enrollmentYear` (за ним групуємо) і `skills` (для множин). Ще є `TextAnalyzer` і `CsvLoader`, яких у списку файлів не було.

## Приклад використання класів

```dart
final uni = University(name: 'Мій університет');
uni.addStudent(Student(
  id: 's1', firstName: 'Юлія', lastName: 'Кобзева',
  birthDate: DateTime(2005, 3, 14),
));
uni.addCourse(Course(id: 'dart1', name: 'Dart', description: '',
    credits: 4, instructor: 'Шевчук'));

final s = uni.findStudentById('s1')!;
s.enrollInCourse('dart1');
s.addGrade('dart1', 94);   // без запису на курс кине ArgumentError

print(s.gpa);                              // 94.0
print(uni.getAvailableCoursesForStudent('s1')); // курси, на які ще можна
print(uni.generateStatistics());
```

`Course.canStudentEnroll` дивиться, чи студент ще не записаний і чи здав усі `prerequisites` (оцінка від 60).

## Тести й покриття

```
dart analyze
dart test
dart test --coverage=coverage
dart run coverage:format_coverage --lcov --in=coverage --out=coverage/lcov.info --report-on=lib
```

41 тест, усі проходять, `dart analyze` без зауважень. Покриття рядків у `lib/` - 95,9 % (234 з 244), по файлах у `docs/coverage.txt`. Що лишилось непокритим - дрібниці на кшталт `toString()` і окремих гілок у `Calculator`, `Course`, `Student`.

## Швидкодія

У task5 порівнюю п'ять запитів по 500 мс (імітація API через `Future.delayed`): по черзі й через `Future.wait`.

| Спосіб | Час |
|---|---|
| послідовно | 2574 мс |
| `Future.wait` | 517 мс |

Виходить приблизно 5x, що й очікувалось: при паралельному виконанні час дорівнює найповільнішому запиту, а не сумі. Це один запуск на моєму ПК, тож цифри трохи гуляють.

## UML

Діаграма класів у Mermaid: [docs/uml.md](docs/uml.md).

## Труднощі

- Спочатку `Student` і `University` не мали спільного предка, і для списку «усі люди університету» довелось би робити `List<Object>`. Тому винесла `Person`.
- Слово «кому-небудь» розбивалось на два слова, а окремий дефіс «-» рахувався словом (видно було в топі слів у task2). Виправила регулярний вираз: дефіс і апостроф допустимі лише всередині слова.
- У task1 аналізатор лаяв «мертвий код» на `String? x; x?.length`, бо бачив, що там завжди null. Тепер значення приходить із функції.

## Скриншоти

Скриншоти виконання програм - у `docs/screenshots/` (поки не додані).

## Декларація використання ШІ

Під час роботи користувалася ШІ (Claude): для налагодження коду і як довідником.
