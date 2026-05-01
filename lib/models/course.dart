// models/course.dart
class Course {
  final String name;
  final double credit;
  final int grade;

  Course({required this.name, required this.credit, required this.grade});

  String get gradeLetter {
    switch (grade) {
      case 5:
        return 'A';
      case 4:
        return 'B+';
      case 3:
        return 'B';
      case 2:
        return 'C';
      case 1:
        return 'D';
      case 0:
        return 'E';
      default:
        return 'N/A';
    }
  }
}