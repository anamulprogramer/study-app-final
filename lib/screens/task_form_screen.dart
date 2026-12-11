import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task});
  final Task? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(text: widget.task?.title);
  late final _notesController = TextEditingController(text: widget.task?.description);
  late String _subject = widget.task?.subject ?? 'Software Engineering';
  late DateTime _dueDate = widget.task?.dueDate ?? DateTime.now().add(const Duration(days: 1));
  late int _priority = widget.task?.priority ?? 1; // 0 Low, 1 Medium, 2 High
  bool _saving = false;

  final List<String> _subjects = [
    'Software Engineering',
    'Computer Science',
    'Mathematics',
    'Physics',
    'Chemistry',
    'General Study',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate),
    );
    if (t == null) return;
    setState(() => _dueDate = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final p = context.read<TaskProvider>();
    final old = widget.task;

    final ok = old == null
        ? await p.add(Task(
            id: '',
            title: _titleController.text.trim(),
            description: _notesController.text.trim(),
            subject: _subject,
            dueDate: _dueDate,
            priority: _priority,
            isDone: false,
            createdAt: DateTime.now(),
          ))
        : await p.update(old.copyWith(
            title: _titleController.text.trim(),
            description: _notesController.text.trim(),
            subject: _subject,
            dueDate: _dueDate,
            priority: _priority,
          ));

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(p.error ?? 'Save failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Curved Banner
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 12,
                left: 16,
                right: 16,
                bottom: 28,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E1053), Color(0xFF4C1D95), Color(0xFF6D28D9)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Expanded(
                        child: Text(
                          'Add New Task',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check_circle_rounded, color: Color(0xFFA78BFA), size: 28),
                        onPressed: _saving ? null : _save,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // 3D Clipboard & Clock Graphic
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x28FFFFFF),
                    ),
                    child: const Icon(Icons.assignment_rounded, size: 58, color: Color(0xFFC4B5FD)),
                  ),
                ],
              ),
            ),

            // Form Container
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Task Title *
                    const Text('Task Title *', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E1B4B))),
                    const SizedBox(height: 6),
                    _inputBox(
                      child: TextFormField(
                        controller: _titleController,
                        style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E1B4B)),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Complete Flutter Project',
                          border: InputBorder.none,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Subject
                    const Text('Subject', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E1B4B))),
                    const SizedBox(height: 6),
                    _inputBox(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _subjects.contains(_subject) ? _subject : 'Software Engineering',
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF5B21B6)),
                          items: _subjects
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Row(
                                      children: [
                                        const Icon(Icons.school_rounded, color: Color(0xFF7C3AED), size: 20),
                                        const SizedBox(width: 10),
                                        Text(
                                          s,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF1E1B4B),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _subject = v!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Due Date
                    const Text('Due Date', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E1B4B))),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickDueDate,
                      borderRadius: BorderRadius.circular(20),
                      child: _inputBox(
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, color: Color(0xFF5B21B6), size: 20),
                            const SizedBox(width: 12),
                            Text(
                              DateFormat('MMM d, yyyy - h:mm a').format(_dueDate),
                              style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E1B4B)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Priority Pills
                    const Text('Priority', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E1B4B))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _priorityPill(0, 'Low', const Color(0xFF10B981))),
                        const SizedBox(width: 8),
                        Expanded(child: _priorityPill(1, 'Medium', const Color(0xFFF59E0B))),
                        const SizedBox(width: 8),
                        Expanded(child: _priorityPill(2, 'High', const Color(0xFFEF4444))),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Notes (Optional)
                    const Text('Notes (Optional)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E1B4B))),
                    const SizedBox(height: 6),
                    _inputBox(
                      child: TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E1B4B)),
                        decoration: const InputDecoration(
                          hintText: 'Add some notes...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Add Task Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)]),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [BoxShadow(color: Color(0x3D6C35D9), blurRadius: 16, offset: Offset(0, 6))],
                        ),
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: _saving
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  widget.task == null ? 'Add Task' : 'Update Task',
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputBox({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDDD6FE)),
        boxShadow: const [BoxShadow(color: Color(0x0C0D0A30), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: child,
    );
  }

  Widget _priorityPill(int value, String label, Color color) {
    final selected = _priority == value;
    return InkWell(
      onTap: () => setState(() => _priority = value),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? color : const Color(0xFFE2E8F0), width: selected ? 2 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontWeight: FontWeight.w800, color: selected ? color : const Color(0xFF64748B), fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
