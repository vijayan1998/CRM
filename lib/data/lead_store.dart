import 'package:flutter/material.dart';

class SavedLead {
  final String name;
  final List<String> tasks;
  final List<String> assignedUsers;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;

  SavedLead({
    required this.name,
    required this.tasks,
    required this.assignedUsers,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
  });
}

class LeadStore {
  LeadStore._();
  static final LeadStore instance = LeadStore._();

  final ValueNotifier<List<SavedLead>> leads =
      ValueNotifier<List<SavedLead>>([]);

  void add(SavedLead lead) {
    leads.value = [lead, ...leads.value];
  }

  void remove(int index) {
    final updated = List<SavedLead>.from(leads.value);
    updated.removeAt(index);
    leads.value = updated;
  }

  /// Returns all unique user names assigned to any saved lead.
  Set<String> get assignedUserNames =>
      leads.value.expand((l) => l.assignedUsers).toSet();

  /// Returns all saved leads assigned to a given user.
  List<SavedLead> leadsForUser(String name) =>
      leads.value.where((l) => l.assignedUsers.contains(name)).toList();
}
