import 'package:flutter/material.dart';
import '../../data/lead_store.dart';
import '../../data/leads_data.dart';
import '../user_detail_screen.dart';

class UserListTab extends StatefulWidget {
  const UserListTab({super.key});

  @override
  State<UserListTab> createState() => _UserListTabState();
}

class _UserListTabState extends State<UserListTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Combine users from static data + users assigned to store leads.
  List<AppUser> _buildUserList() {
    final storeNames = LeadStore.instance.assignedUserNames;

    // Existing sample users who have sample leads OR store leads
    final existing = sampleUsers.where((u) {
      final hasStaticLead = leadsForUser(u.firstName).isNotEmpty;
      final hasStoreLead = storeNames.contains(u.firstName);
      return hasStaticLead || hasStoreLead;
    }).toList();

    // Users in the store but NOT in sampleUsers (new names)
    final existingNames = sampleUsers.map((u) => u.firstName).toSet();
    final extraNames =
        storeNames.where((n) => !existingNames.contains(n)).toSet();
    final extra = extraNames
        .map((n) => AppUser(
              firstName: n,
              fullName: n,
              email: '',
              role: 'Agent',
              isActive: true,
            ))
        .toList();

    return [...existing, ...extra];
  }

  List<AppUser> _applySearch(List<AppUser> users) {
    if (_query.isEmpty) return users;
    final q = _query.toLowerCase();
    return users
        .where((u) =>
            u.fullName.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.role.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<SavedLead>>(
      valueListenable: LeadStore.instance.leads,
      builder: (context, storeLeads, _) {
        final users = _applySearch(_buildUserList());

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search users...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 0, horizontal: 12),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() {
                            _searchController.clear();
                            _query = '';
                          }),
                        )
                      : null,
                ),
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${users.length} user${users.length == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: users.isEmpty
                  ? const Center(child: Text('No users found'))
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(12, 4, 12, 16),
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        final staticLeads = leadsForUser(user.firstName);
                        final savedLeads =
                            LeadStore.instance.leadsForUser(user.firstName);
                        return _UserCard(
                          user: user,
                          leads: staticLeads,
                          savedLeads: savedLeads,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ── User card ────────────────────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  final AppUser user;
  final List<Lead> leads;
  final List<SavedLead> savedLeads;

  const _UserCard({
    required this.user,
    required this.leads,
    required this.savedLeads,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalCount = leads.length + savedLeads.length;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 3,
      color: Colors.white,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => UserDetailsScreen(leads: leads),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      user.firstName[0],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.fullName,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        if (user.email.isNotEmpty)
                          Text(user.email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(user.role,
                          style: theme.textTheme.labelSmall?.copyWith(
                              color:
                                  theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      _ActiveBadge(isActive: user.isActive),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),

              // Lead count
              Row(
                children: [
                  Icon(Icons.assignment_outlined,
                      size: 14, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    '$totalCount lead${totalCount == 1 ? '' : 's'} assigned',
                    style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Static lead chips
              if (leads.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      leads.map((l) => _LeadChip(name: l.name, color: l.status.color)).toList(),
                ),

              // Saved lead chips (from LeadDetailScreen)
              if (savedLeads.isNotEmpty) ...[
                if (leads.isNotEmpty) const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: savedLeads
                      .map((l) => _SavedLeadChip(lead: l))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Chips ─────────────────────────────────────────────────────────────────────

class _LeadChip extends StatelessWidget {
  final String name;
  final Color color;
  const _LeadChip({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 6,
                height: 6,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedLeadChip extends StatelessWidget {
  final SavedLead lead;
  const _SavedLeadChip({required this.lead});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_outline,
                size: 11, color: theme.colorScheme.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                lead.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Badges ────────────────────────────────────────────────────────────────────

class _ActiveBadge extends StatelessWidget {
  final bool isActive;
  const _ActiveBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.grey.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
            fontSize: 11,
            color: isActive ? Colors.green : Colors.grey,
            fontWeight: FontWeight.w600),
      ),
    );
  }
}
