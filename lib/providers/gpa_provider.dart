// providers/gpa_provider.dart
import 'package:flutter/material.dart';
import '../models/course.dart';

class GpaProvider extends ChangeNotifier {
  final List<Course> _courses = [];
  double _gpa = 0.0;

  List<Course> get courses => _courses;
  double get gpa => _gpa;
  bool get hasCourses => _courses.isNotEmpty;

  void addCourse(String name, double credit, int grade) {
    _courses.add(Course(name: name, credit: credit, grade: grade));
    _calculateGpa();
  }

  void updateCourse(int index, String name, double credit, int grade) {
    _courses[index] = Course(name: name, credit: credit, grade: grade);
    _calculateGpa();
  }

  void removeCourse(int index) {
    _courses.removeAt(index);
    _calculateGpa();
  }

  void _calculateGpa() {
    if (_courses.isEmpty) {
      _gpa = 0.0;
    } else {
      double totalCredits = 0.0;
      double totalGradePoints = 0.0;
      for (var course in _courses) {
        totalCredits += course.credit;
        totalGradePoints += course.credit * course.grade;
      }
      _gpa = totalCredits > 0 ? totalGradePoints / totalCredits : 0.0;
    }
    notifyListeners();
  }
}