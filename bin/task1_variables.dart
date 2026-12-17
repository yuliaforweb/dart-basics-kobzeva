import 'package:dart_basics_kobzeva/utils/calculator.dart';

void main() {
  print('=== Dart Variables & Types Demo ===');

  demonstrateNumbers();
  demonstrateStrings();
  demonstrateBooleans();
  demonstrateCollections();
  demonstrateNullSafety();
  demonstrateCalculator();
}

void demonstrateNumbers() {
  print('\n--- Числа ---');
  int apples = 7;
  double price = 12.5;
  num total = apples * price; // num приймає і int, і double
  print('$apples яблук по $price = $total');

  print('Ціле ділення: ${17 ~/ 5}, залишок: ${17 % 5}, звичайне: ${17 / 5}');
  print('Піднесення до степеня через *: ${2 * 2 * 2 * 2 * 2}');

  // перетворення типів
  final fromText = int.parse('42');
  final asDouble = fromText.toDouble();
  final rounded = 3.7.round();
  final truncated = 3.7.toInt();
  print('parse: $fromText, toDouble: $asDouble, round: $rounded, toInt: $truncated');
  print('tryParse("abc") = ${int.tryParse('abc')}');
  print('0.1 + 0.2 = ${0.1 + 0.2} (double не точний)');
}

void demonstrateStrings() {
  print('\n--- Рядки ---');
  const name = 'Юлія';
  var greeting = 'Привіт, $name! Довжина імені: ${name.length}';
  print(greeting);

  final multi = '''Перший рядок
Другий рядок
\tз табуляцією''';
  print(multi);

  const raw = r'Шлях C:\temp\new - \n тут не переніс';
  print(raw);

  const sample = '  Dart is fun  ';
  print('trim: "${sample.trim()}"');
  print('upper: ${sample.trim().toUpperCase()}');
  print('replace: ${sample.trim().replaceAll('fun', 'strict')}');
  print('split: ${sample.trim().split(' ')}');
  print('contains "is": ${sample.contains('is')}');
  print('substring: ${sample.trim().substring(0, 4)}');
  print('padLeft: "${'7'.padLeft(3, '0')}"');
}

void demonstrateBooleans() {
  print('\n--- Булеві значення ---');
  const age = 19;
  final isAdult = age >= 18;
  final hasTicket = false;
  print('Дорослий: $isAdult, квиток: $hasTicket');
  print('&&: ${isAdult && hasTicket}, ||: ${isAdult || hasTicket}, !: ${!hasTicket}');

  final status = isAdult ? 'можна' : 'не можна';
  print('Умовний вираз: $status');
  print('Порівняння рядків: ${'a'.compareTo('b')}, ${'abc' == 'abc'}');
}

void demonstrateCollections() {
  print('\n--- Колекції ---');
  final list = <int>[5, 3, 8, 1];
  list.add(10);
  list.sort();
  print('List: $list, перший: ${list.first}, останній: ${list.last}');

  final tags = ['dart', 'flutter', 'dart'];
  final set = tags.toSet();
  print('List $tags -> Set (дублі зникли): $set');

  final map = <String, int>{'Київ': 3000000, 'Львів': 720000};
  map['Одеса'] = 1000000;
  print('Map: $map, ключі: ${map.keys.toList()}');
  map.forEach((city, pop) => print('  $city -> $pop'));
}

void demonstrateNullSafety() {
  print('\n--- Null safety ---');
  String? nickname = findNickname(); // може бути null
  print('nickname = $nickname');
  print('?. -> ${nickname?.length}');
  print('?? -> ${nickname ?? 'без прізвиська'}');

  nickname ??= 'Юля'; // присвоїти, лише якщо null
  print('після ??= : $nickname');
  print('! -> ${nickname.length}');

  late final String computed; // ініціалізуємо пізніше, один раз
  computed = 'обчислено'.toUpperCase();
  print('late: $computed');

  print('named required: ${describe(name: 'Тест', level: 3)}');
}

String? findNickname() => null;

String describe({required String name, int level = 1}) => '$name (рівень $level)';

void demonstrateCalculator() {
  print('\n--- Калькулятор ---');
  const calc = Calculator();
  for (final expr in ['2 + 3', '10 / 4', '7 * 6', '2 ^ 10', '5 / 0', '3 % 2']) {
    try {
      print('$expr = ${calc.evaluate(expr)}');
    } on ArgumentError catch (e) {
      print('$expr -> помилка: ${e.message}');
    } on FormatException catch (e) {
      print('$expr -> не розібрав: ${e.message}');
    }
  }
}
