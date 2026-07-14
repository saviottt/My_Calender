import 'package:flutter/material.dart';

class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String category; // 'Work', 'Personal', 'Holiday', 'Urgent'
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final bool isSpecial;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.category,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.isSpecial,
  });

  TimeOfDay get startTime => TimeOfDay(hour: startHour, minute: startMinute);
  TimeOfDay get endTime => TimeOfDay(hour: endHour, minute: endMinute);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'category': category,
      'startHour': startHour,
      'startMinute': startMinute,
      'endHour': endHour,
      'endMinute': endMinute,
      'isSpecial': isSpecial,
    };
  }

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      category: json['category'] as String,
      startHour: json['startHour'] as int,
      startMinute: json['startMinute'] as int,
      endHour: json['endHour'] as int,
      endMinute: json['endMinute'] as int,
      isSpecial: json['isSpecial'] as bool? ?? false,
    );
  }

  Color get categoryColor {
    switch (category.toLowerCase()) {
      case 'work':
        return Colors.blueAccent;
      case 'personal':
        return Colors.greenAccent;
      case 'holiday':
        return Colors.orangeAccent;
      case 'urgent':
        return Colors.redAccent;
      default:
        return Colors.purpleAccent;
    }
  }

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dateTime,
    String? category,
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
    bool? isSpecial,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      category: category ?? this.category,
      startHour: startHour ?? this.startHour,
      startMinute: startMinute ?? this.startMinute,
      endHour: endHour ?? this.endHour,
      endMinute: endMinute ?? this.endMinute,
      isSpecial: isSpecial ?? this.isSpecial,
    );
  }
}
