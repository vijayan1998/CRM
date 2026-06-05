import 'package:flutter/material.dart';

enum LeadStatus { new_, contacted, qualified, closed, lost }

extension LeadStatusLabel on LeadStatus {
  String get label => switch (this) {
        LeadStatus.new_ => 'New',
        LeadStatus.contacted => 'Contacted',
        LeadStatus.qualified => 'Qualified',
        LeadStatus.closed => 'Closed',
        LeadStatus.lost => 'Lost',
      };

  Color get color => switch (this) {
        LeadStatus.new_ => Colors.blue,
        LeadStatus.contacted => Colors.orange,
        LeadStatus.qualified => Colors.purple,
        LeadStatus.closed => Colors.green,
        LeadStatus.lost => Colors.red,
      };
}

class Lead {
  final String name;
  final String company;
  final String email;
  final String phone;
  final LeadStatus status;
  final String assignedTo;

  const Lead({
    required this.name,
    required this.company,
    required this.email,
    required this.phone,
    required this.status,
    required this.assignedTo,
  });
}

class AppUser {
  final String firstName;
  final String fullName;
  final String email;
  final String role;
  final bool isActive;

  const AppUser({
    required this.firstName,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
  });
}

const sampleUsers = [
  AppUser(firstName: 'Alice', fullName: 'Alice Johnson', email: 'alice@example.com', role: 'Admin', isActive: true),
  AppUser(firstName: 'Bob', fullName: 'Bob Smith', email: 'bob@example.com', role: 'Agent', isActive: true),
  AppUser(firstName: 'Carol', fullName: 'Carol White', email: 'carol@example.com', role: 'Agent', isActive: false),
  AppUser(firstName: 'David', fullName: 'David Lee', email: 'david@example.com', role: 'Manager', isActive: true),
  AppUser(firstName: 'Eva', fullName: 'Eva Martinez', email: 'eva@example.com', role: 'Agent', isActive: true),
];

const sampleLeads = [
  Lead(name: 'James Carter', company: 'Acme Corp', email: 'james@acme.com', phone: '+1 555-0101', status: LeadStatus.new_, assignedTo: 'Alice'),
  Lead(name: 'Sarah Kim', company: 'GlobalTech', email: 'sarah@globaltech.com', phone: '+1 555-0102', status: LeadStatus.contacted, assignedTo: 'Bob'),
  Lead(name: 'Michael Torres', company: 'NextGen Inc', email: 'michael@nextgen.com', phone: '+1 555-0103', status: LeadStatus.qualified, assignedTo: 'Alice'),
  Lead(name: 'Emily Davis', company: 'BlueSky LLC', email: 'emily@bluesky.com', phone: '+1 555-0104', status: LeadStatus.closed, assignedTo: 'Carol'),
  Lead(name: 'Ryan Patel', company: 'Vertex Solutions', email: 'ryan@vertex.com', phone: '+1 555-0105', status: LeadStatus.lost, assignedTo: 'Bob'),
  Lead(name: 'Laura Chen', company: 'Horizon Co', email: 'laura@horizon.com', phone: '+1 555-0106', status: LeadStatus.new_, assignedTo: 'David'),
  Lead(name: 'Kevin Moore', company: 'Skyline Ltd', email: 'kevin@skyline.com', phone: '+1 555-0107', status: LeadStatus.contacted, assignedTo: 'Alice'),
  Lead(name: 'Nina Roberts', company: 'PeakForce', email: 'nina@peakforce.com', phone: '+1 555-0108', status: LeadStatus.qualified, assignedTo: 'Carol'),
];

/// Returns only users who have at least one lead assigned.
List<AppUser> assignedUsers() {
  final assignedNames = sampleLeads.map((l) => l.assignedTo).toSet();
  return sampleUsers.where((u) => assignedNames.contains(u.firstName)).toList();
}

/// Returns all leads assigned to a given user's first name.
List<Lead> leadsForUser(String firstName) =>
    sampleLeads.where((l) => l.assignedTo == firstName).toList();
