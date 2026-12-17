import 'dart:math' as math;

/// Калькулятор для першого завдання. Ділення на нуль і корінь з від'ємного - помилки, а не NaN.
class Calculator {
  const Calculator();

  double add(double a, double b) => a + b;

  double subtract(double a, double b) => a - b;

  double multiply(double a, double b) => a * b;

  double divide(double a, double b) {
    if (b == 0) throw ArgumentError('Ділити на нуль не можна');
    return a / b;
  }

  double power(double base, int exponent) =>
      math.pow(base, exponent).toDouble();

  double sqrt(double x) {
    if (x < 0) throw ArgumentError('Корінь з від\'ємного числа: $x');
    return math.sqrt(x);
  }

  double percentOf(double percent, double total) => total * percent / 100;

  /// Обчислює вираз виду "2 + 3", "10 / 4", "2 ^ 8", тобто число, оператор, число.
  double evaluate(String expression) {
    final parts = expression.trim().split(RegExp(r'\s+'));
    if (parts.length != 3) {
      throw FormatException('Очікую "число оператор число", а не "$expression"');
    }
    final a = double.parse(parts[0]);
    final b = double.parse(parts[2]);
    switch (parts[1]) {
      case '+':
        return add(a, b);
      case '-':
        return subtract(a, b);
      case '*':
        return multiply(a, b);
      case '/':
        return divide(a, b);
      case '^':
        return power(a, b.toInt());
      default:
        throw FormatException('Невідомий оператор "${parts[1]}"');
    }
  }
}
