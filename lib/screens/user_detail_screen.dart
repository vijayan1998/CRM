import 'package:flutter/material.dart';
import '../data/lead_store.dart';
import '../data/tracking_store.dart';

class UserDetailsScreen extends StatefulWidget {
  final List<SavedLead> savedLeads;
  const UserDetailsScreen({super.key, required this.savedLeads});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _leadNameController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedTask;
  String? _selectedPriority;
  String? _selectedStatus;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  @override
  void initState() {
    super.initState();
    if (widget.savedLeads.isNotEmpty) {
      _leadNameController.text = widget.savedLeads
          .map((l) => l.name)
          .join(', ');
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _leadNameController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart
        ? (_startTime ?? TimeOfDay.now())
        : (_endTime ?? _startTime ?? TimeOfDay.now());
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (isStart) {
        _startTime = picked;
        _startTimeController.text = formatted;
        if (_endTime != null && !_endAfterStart()) _endTime = null;
        _endTimeController.clear();
      } else {
        _endTime = picked;
        _endTimeController.text = formatted;
      }
    });
  }

  bool _endAfterStart() {
    if (_startTime == null || _endTime == null) return false;
    final start = _startTime!.hour * 60 + _startTime!.minute;
    final end = _endTime!.hour * 60 + _endTime!.minute;
    return end > start;
  }

  String get _totalHours {
    if (_startTime == null || _endTime == null) return '--';
    final start = _startTime!.hour * 60 + _startTime!.minute;
    final end = _endTime!.hour * 60 + _endTime!.minute;
    final diff = end - start;
    if (diff <= 0) return 'Invalid range';
    final h = diff ~/ 60;
    final m = diff % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = picked;
      _dateController.text =
          '${picked.day.toString().padLeft(2, '0')}/'
          '${picked.month.toString().padLeft(2, '0')}/'
          '${picked.year}';
    });
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;

    TrackingStore.instance.add(
      TrackingRecord(
        date: _dateController.text,
        leadName: _leadNameController.text.trim(),
        taskName: _selectedTask ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _selectedPriority ?? '',
        status: _selectedStatus ?? '',
        startTime: _startTimeController.text,
        endTime: _endTimeController.text,
        totalHours: _totalHours,
        savedAt: DateTime.now(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Saved to Tracking!'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('User Details', style: TextStyle(color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date field
              _SectionLabel('Date'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: 'Select Date',
                  hintText: 'DD/MM/YYYY',
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  suffixIcon: _selectedDate != null
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() {
                            _selectedDate = null;
                            _dateController.clear();
                          }),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please select a date' : null,
              ),
              const SizedBox(height: 10),
              // Lead name field
              _SectionLabel('Leads'),
              const SizedBox(height: 10),
              TextFormField(
                readOnly: true,
                controller: _leadNameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Lead Name',
                  hintText: 'Enter Lead Name',
                  prefixIcon: const Icon(Icons.assignment_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Lead name is required'
                    : null,
              ),
              const SizedBox(height: 16),
              // Task dropdown
              _SectionLabel('Task'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedTask,
                decoration: InputDecoration(
                  labelText: 'Select Task',
                  prefixIcon: const Icon(Icons.task_alt_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
                items: widget.savedLeads
                    .expand((l) => l.tasks)
                    .toSet()
                    .map((task) => DropdownMenuItem(
                          value: task,
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_outline,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.secondary),
                              const SizedBox(width: 8),
                              Text(task,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedTask = v),
                validator: (v) =>
                    v == null ? 'Please select a task' : null,
              ),
              const SizedBox(height: 12),
              // Description field
              _SectionLabel('Description'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  labelText: 'Enter Description',
                  hintText: 'Add details...',
                  alignLabelWithHint: true,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 64),
                    child: Icon(Icons.description_outlined),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Description is required'
                    : null,
              ),
              const SizedBox(height: 24),

              // Priority dropdown
              _SectionLabel('Priority'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedPriority,
                decoration: InputDecoration(
                  labelText: 'Select Priority',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'High',
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.black,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'High',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Medium',
                    child: Row(
                      children: [
                        Icon(
                          Icons.remove_rounded,
                          color: Colors.black,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Medium',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Low',
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_downward_rounded,
                          color: Colors.black,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Low',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _selectedPriority = value),
                validator: (v) => v == null ? 'Please select a priority' : null,
              ),
              const SizedBox(height: 24),

              // Status dropdown
              _SectionLabel('Status'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Select Status',
                  prefixIcon: const Icon(Icons.track_changes_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Not Started',
                    child: Row(
                      children: [
                        Icon(
                          Icons.radio_button_unchecked,
                          color: Colors.grey,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Not Started',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'In Progress',
                    child: Row(
                      children: [
                        Icon(
                          Icons.timelapse_rounded,
                          color: Colors.blue,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'In Progress',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'On Hold',
                    child: Row(
                      children: [
                        Icon(
                          Icons.pause_circle_outline,
                          color: Colors.orange,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'On Hold',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Completed',
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Completed',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _selectedStatus = value),
                validator: (v) => v == null ? 'Please select a status' : null,
              ),
              const SizedBox(height: 24),

              // Time fields
              _SectionLabel('Time'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startTimeController,
                      readOnly: true,
                      onTap: () => _pickTime(isStart: true),
                      decoration: InputDecoration(
                        labelText: 'Start Time',
                        hintText: 'HH:MM',
                        prefixIcon: const Icon(Icons.schedule_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _endTimeController,
                      readOnly: true,
                      onTap: () => _pickTime(isStart: false),
                      decoration: InputDecoration(
                        labelText: 'End Time',
                        hintText: 'HH:MM',
                        prefixIcon: const Icon(Icons.schedule_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (!_endAfterStart()) return 'Must be after start';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextFormField(
                readOnly: true,
                controller: TextEditingController(
                  text: (_startTime != null && _endTime != null)
                      ? _totalHours
                      : '',
                ),
                decoration: InputDecoration(
                  labelText: 'Total Hours',
                  hintText: 'Auto-calculated',
                  prefixIcon: const Icon(Icons.timelapse_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _onSave,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
        letterSpacing: 0.5,
      ),
    );
  }
}
