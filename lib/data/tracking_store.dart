import 'package:flutter/material.dart';

class TrackingRecord {
  final String date;
  final String leadName;
  final String taskName;
  final String name;
  final String description;
  final String priority;
  final String status;
  final String startTime;
  final String endTime;
  final String totalHours;
  final DateTime savedAt;

  TrackingRecord({
    required this.date,
    required this.leadName,
    required this.taskName,
    required this.name,
    required this.description,
    required this.priority,
    required this.status,
    required this.startTime,
    required this.endTime,
    required this.totalHours,
    required this.savedAt,
  });
}

class TrackingStore {
  TrackingStore._();
  static final TrackingStore instance = TrackingStore._();

  final ValueNotifier<List<TrackingRecord>> records =
      ValueNotifier<List<TrackingRecord>>([]);

  void add(TrackingRecord record) {
    records.value = [record, ...records.value];
  }

  void remove(int index) {
    final updated = List<TrackingRecord>.from(records.value);
    updated.removeAt(index);
    records.value = updated;
  }
}
