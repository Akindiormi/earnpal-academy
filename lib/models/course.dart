import 'package:flutter/material.dart';

class Lesson {
  final String id;
  final String title;
  final String duration;
  final String body;
  final List<String> actionSteps;
  final List<String> keyTakeaways;

  const Lesson({
    required this.id,
    required this.title,
    required this.duration,
    required this.body,
    required this.actionSteps,
    required this.keyTakeaways,
  });
}

class Course {
  final String id;
  final String title;
  final String description;
  final String category;
  final IconData icon;
  final Color accentColor;
  final List<Lesson> lessons;
  final String level; // Beginner / Intermediate

  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.accentColor,
    required this.lessons,
    this.level = 'Beginner',
  });

  int get lessonCount => lessons.length;
  int get estimatedMinutes => lessons.length * 6;
}
