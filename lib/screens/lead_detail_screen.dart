import 'package:flutter/material.dart';
import '../data/lead_store.dart';

const _userOptions = ['Alice', 'Bob', 'Carol', 'David', 'Eva'];


class LeadDetailScreen extends StatefulWidget {
  final String leadName;
  final String? initialAssignedTo;

  const LeadDetailScreen({
    super.key,
    required this.leadName,
    this.initialAssignedTo,
  });

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late List<String> _selectedUsers;
  DateTime? _startDate;
  DateTime? _endDate;

  final List<String> _selectedTasks = [];
  final List<String> _availableTaskOptions = [];
  final _newTaskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.leadName);
    _selectedUsers = widget.initialAssignedTo != null
        ? [widget.initialAssignedTo!]
        : [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _newTaskController.dispose();
    super.dispose();
  }

  void _addCustomTask() {
    final task = _newTaskController.text.trim();
    if (task.isEmpty) return;
    setState(() {
      if (!_availableTaskOptions.contains(task)) {
        _availableTaskOptions.add(task);
      }
      if (!_selectedTasks.contains(task)) {
        _selectedTasks.add(task);
      }
      _newTaskController.clear();
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? (_startDate ?? DateTime.now()));
    final firstDate = isStart ? DateTime(2020) : (_startDate ?? DateTime(2020));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) _endDate = null;
      } else {
        _endDate = picked;
      }
    });
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTasks.isEmpty) {
      _showError('Please select at least one task.');
      return;
    }
    if (_selectedUsers.isEmpty) {
      _showError('Please assign at least one user.');
      return;
    }
    if (_startDate == null) {
      _showError('Please select a start date.');
      return;
    }
    if (_endDate == null) {
      _showError('Please select an end date.');
      return;
    }
    LeadStore.instance.add(
      SavedLead(
        name: _nameController.text.trim(),
        tasks: List<String>.from(_selectedTasks),
        assignedUsers: List<String>.from(_selectedUsers),
        startDate: _startDate!,
        endDate: _endDate!,
        createdAt: DateTime.now(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lead "${_nameController.text}" saved!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.of(context).pop();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.error,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNew = widget.leadName.isEmpty;

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLow,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            actions: [
              TextButton.icon(
                onPressed: _onSave,
                icon: Icon(
                  Icons.check_rounded,
                  color: theme.colorScheme.onPrimary,
                  size: 18,
                ),
                label: Text(
                  'Save',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onPrimary.withValues(
                              alpha: 0.2,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            isNew
                                ? Icons.add_business_outlined
                                : Icons.leaderboard_outlined,
                            color: theme.colorScheme.onPrimary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isNew ? 'New Lead' : 'Edit Lead',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onPrimary.withValues(
                                    alpha: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isNew
                                    ? 'Fill in the details below'
                                    : _nameController.text,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Lead Info card
                    _FormCard(
                      title: 'Lead Info',
                      icon: Icons.info_outline_rounded,
                      child: TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Lead Name',
                          hintText: 'Enter lead name',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: theme.colorScheme.surface,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Lead name is required'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Task Assign card
                    _FormCard(
                      title: 'Task Assign',
                      icon: Icons.task_alt_outlined,
                      subtitle: 'Select one or more tasks',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _newTaskController,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _addCustomTask(),
                                  decoration: InputDecoration(
                                    hintText: 'New task name...',
                                    prefixIcon: const Icon(
                                      Icons.edit_note_outlined,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: theme.colorScheme.surface,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                onPressed: _addCustomTask,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _TaskMultiSelect(
                            options: _availableTaskOptions,
                            selected: _selectedTasks,
                            onChanged: (tasks) => setState(() {
                              _selectedTasks.clear();
                              _selectedTasks.addAll(tasks);
                            }),
                          ),
                          if (_selectedTasks.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, left: 2),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    size: 13,
                                    color: theme.colorScheme.error,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Please select at least one task',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Assign Users card
                    _FormCard(
                      title: 'Assign Users',
                      icon: Icons.group_outlined,
                      subtitle: 'Select one or more team members',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _UserMultiSelect(
                            options: _userOptions,
                            selected: _selectedUsers,
                            onChanged: (users) =>
                                setState(() => _selectedUsers = users),
                          ),
                          if (_selectedUsers.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, left: 2),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    size: 13,
                                    color: theme.colorScheme.error,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Please assign at least one user',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Duration card
                    _FormCard(
                      title: 'Lead Duration',
                      icon: Icons.date_range_outlined,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _DatePickerField(
                                  label: 'Start Date',
                                  date: _startDate,
                                  icon: Icons.play_circle_outline,
                                  onTap: () => _pickDate(isStart: true),
                                  fmt: _fmt,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _DatePickerField(
                                  label: 'End Date',
                                  date: _endDate,
                                  icon: Icons.stop_circle_outlined,
                                  onTap: () => _pickDate(isStart: false),
                                  fmt: _fmt,
                                ),
                              ),
                            ],
                          ),
                          if (_startDate != null && _endDate != null) ...[
                            const SizedBox(height: 14),
                            _DurationSummary(
                              start: _startDate!,
                              end: _endDate!,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _onSave,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text(
                          'Save Lead',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reusable form card ──────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? subtitle;
  final Widget child;

  const _FormCard({
    required this.title,
    required this.icon,
    required this.child,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Date picker field ───────────────────────────────────────────────────────

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final IconData icon;
  final VoidCallback onTap;
  final String Function(DateTime) fmt;

  const _DatePickerField({
    required this.label,
    required this.date,
    required this.icon,
    required this.onTap,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDate = date != null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: hasDate
              ? theme.colorScheme.primary.withValues(alpha: 0.06)
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
          border: Border.all(
            color: hasDate
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withValues(alpha: 0.5),
            width: hasDate ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: hasDate
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: hasDate
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasDate ? fmt(date!) : 'Select',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: hasDate ? FontWeight.w600 : null,
                      color: hasDate
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 20,
              color: hasDate
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Duration summary ────────────────────────────────────────────────────────

class _DurationSummary extends StatelessWidget {
  final DateTime start;
  final DateTime end;
  const _DurationSummary({required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = end.difference(start).inDays;
    final weeks = (days / 7).floor();
    final remaining = days % 7;
    final label = weeks > 0
        ? '$weeks week${weeks > 1 ? 's' : ''}${remaining > 0 ? ' $remaining day${remaining > 1 ? 's' : ''}' : ''}'
        : '$days day${days == 1 ? '' : 's'}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.secondaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.timelapse_rounded,
            size: 20,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Duration',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.onPrimaryContainer.withValues(
                alpha: 0.15,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$days days',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Task multi-select ───────────────────────────────────────────────────────

class _TaskMultiSelect extends StatelessWidget {
  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const _TaskMultiSelect({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 10,
      children: options.map((task) {
        final isSelected = selected.contains(task);
        return GestureDetector(
          onTap: () {
            final updated = List<String>.from(selected);
            isSelected ? updated.remove(task) : updated.add(task);
            onChanged(updated);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.secondary
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.secondary
                    : theme.colorScheme.outline.withValues(alpha: 0.4),
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: theme.colorScheme.secondary.withValues(
                          alpha: 0.3,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  size: 14,
                  color: isSelected
                      ? theme.colorScheme.onSecondary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  task,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? theme.colorScheme.onSecondary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── User multi-select ───────────────────────────────────────────────────────

class _UserMultiSelect extends StatelessWidget {
  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const _UserMultiSelect({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 10,
      children: options.map((user) {
        final isSelected = selected.contains(user);
        return GestureDetector(
          onTap: () {
            final updated = List<String>.from(selected);
            isSelected ? updated.remove(user) : updated.add(user);
            onChanged(updated);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline.withValues(alpha: 0.4),
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: isSelected
                      ? theme.colorScheme.onPrimary.withValues(alpha: 0.25)
                      : theme.colorScheme.primary.withValues(alpha: 0.15),
                  child: Text(
                    user[0],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  user,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: theme.colorScheme.onPrimary,
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
