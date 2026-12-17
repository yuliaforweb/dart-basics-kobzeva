/// Спільна основа для студента й викладача.
abstract class Person {
  Person({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
  });

  final String id;
  final String firstName;
  final String lastName;
  final DateTime birthDate;

  String get fullName;
  int get age;
  String get role;
}

/// Повних років на дату [on]. Окремо від DateTime.now(), щоб тести не залежали від дня запуску.
int yearsBetween(DateTime birth, DateTime on) {
  var years = on.year - birth.year;
  final hadBirthday = on.month > birth.month ||
      (on.month == birth.month && on.day >= birth.day);
  if (!hadBirthday) years--;
  return years;
}
