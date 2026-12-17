import 'package:dart_basics_kobzeva/utils/text_analyzer.dart';

void main() {
  print('=== Dart Functions Demo ===');

  testBasicFunctions();
  testAdvancedFunctions();
  testFunctionalProgramming();
  testTextAnalyzer();
}

// 1. Звичайні функції

int calculateSum(int a, int b) => a + b;

double calculateAverage(List<double> numbers) {
  if (numbers.isEmpty) return 0;
  return numbers.reduce((a, b) => a + b) / numbers.length;
}

// 2. Необов'язкові й іменовані параметри

String formatName(String firstName, String lastName,
    {String? middleName, bool uppercase = false}) {
  final parts = [lastName, firstName, if (middleName != null) middleName];
  final result = parts.join(' ');
  return uppercase ? result.toUpperCase() : result;
}

/// Позиційний необов'язковий параметр у квадратних дужках.
String greet(String name, [String greeting = 'Привіт']) => '$greeting, $name!';

// 4. Рекурсія

int fibonacci(int n) {
  if (n < 0) throw ArgumentError('n має бути >= 0');
  if (n < 2) return n;
  return fibonacci(n - 1) + fibonacci(n - 2);
}

int factorial(int n) {
  if (n < 0) throw ArgumentError('Факторіал від від\'ємного не існує');
  return n <= 1 ? 1 : n * factorial(n - 1);
}

void testBasicFunctions() {
  print('\n--- Звичайні функції ---');
  print('sum(4, 5) = ${calculateSum(4, 5)}');
  print('average = ${calculateAverage([80, 92.5, 71])}');
  print('average порожнього = ${calculateAverage([])}');
}

void testAdvancedFunctions() {
  print('\n--- Параметри ---');
  print(formatName('Юлія', 'Кобзева'));
  print(formatName('Юлія', 'Кобзева', middleName: 'Олегівна'));
  print(formatName('Юлія', 'Кобзева', uppercase: true));
  print(greet('Дарина'));
  print(greet('Дарина', 'Добрий день'));
  print('fibonacci(10) = ${fibonacci(10)}');
  print('factorial(6) = ${factorial(6)}');
}

/// Повертає функцію, яка пам'ятає лічильник (closure).
int Function() makeCounter() {
  var count = 0;
  return () => ++count;
}

int applyTwice(int x, int Function(int) f) => f(f(x));

void testFunctionalProgramming() {
  print('\n--- Функції як значення ---');
  final numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  final squares = numbers.map((n) => n * n).toList();
  final evens = numbers.where((n) => n.isEven).toList();
  final sum = numbers.fold<int>(0, (acc, n) => acc + n);
  final product = numbers.take(5).reduce((a, b) => a * b);
  print('квадрати: $squares');
  print('парні: $evens');
  print('сума fold: $sum, добуток перших п\'яти: $product');

  print('applyTwice(3, x * 2) = ${applyTwice(3, (x) => x * 2)}');

  final counterA = makeCounter();
  final counterB = makeCounter();
  print('A: ${counterA()}, ${counterA()}, ${counterA()}');
  print('B: ${counterB()} (окремий лічильник)');
}

void testTextAnalyzer() {
  print('\n--- Аналізатор тексту ---');
  const text = 'Dart - мова для Flutter. Flutter - це фреймворк. '
      'Хто вчить Dart, той швидко пише Flutter!';
  final r = TextAnalyzer.analyze(text);
  print('Символів: ${r.characters} (без пробілів: ${r.charactersNoSpaces})');
  print('Слів: ${r.words}, речень: ${r.sentences}');
  print('Найдовше слово: ${r.longestWord}');
  print('Найчастіші: ${r.topWords}');
}
