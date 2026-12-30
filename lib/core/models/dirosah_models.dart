import 'package:flutter/material.dart';

class IndonesianCity {
  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final int utcOffsetHours;
  final String timezoneCode; // WIB, WITA, WIT

  const IndonesianCity({
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.utcOffsetHours,
    required this.timezoneCode,
  });

  String get fullName => '$name, $province';
}

class PrayerItem {
  final String id;
  final String name;
  final String arabicName;
  final String rakaatInfo;
  final DateTime dateTime;
  final String timeString;
  final IconData icon;
  final bool isObligatory; // True for 5 waktu fardhu
  bool isCompleted;
  bool isNotificationOn;

  PrayerItem({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.rakaatInfo,
    required this.dateTime,
    required this.timeString,
    required this.icon,
    this.isObligatory = true,
    this.isCompleted = false,
    this.isNotificationOn = true,
  });
}

class HabitItem {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String rewardNote;
  final IconData icon;
  bool isCompleted;

  HabitItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.rewardNote,
    required this.icon,
    this.isCompleted = false,
  });
}

class UmrahTransaction {
  final String id;
  final String title;
  final double amount; // In IDR
  final DateTime date;
  final String category;

  UmrahTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });
}

class DailyAyah {
  final String surahName;
  final int surahNumber;
  final int ayahNumber;
  final String arabicText;
  final String latinText;
  final String translationId;
  final String reflectionSummary;

  const DailyAyah({
    required this.surahName,
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    required this.latinText,
    required this.translationId,
    required this.reflectionSummary,
  });
}

class DhikrPreset {
  final String id;
  final String title;
  final String arabic;
  final String latin;
  final String meaningId;
  final int target;

  const DhikrPreset({
    required this.id,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.meaningId,
    required this.target,
  });
}
