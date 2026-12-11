import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'auth_screen.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';

class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key});

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<TaskProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const TeacherHomeScreen(),
      const TeacherAssignedTasksScreen(),
      const TeacherStudentProgressScreen(),
      const TeacherSettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      body: IndexedStack(index: _index, children: pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: 60,
        height: 60,
        child: FloatingActionButton(
          heroTag: 'teacherAdd',
          elevation: 6,
          backgroundColor: const Color(0xFF6366F1),
          shape: const CircleBorder(),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TeacherAssignTaskScreen()),
          ),
          child: const Icon(Icons.add_rounded, size: 36, color: Colors.white),
        ),
      ),
      bottomNavigationBar: Container(
        height: 78,
        decoration: const BoxDecoration(
          color: Color(0xFF0B0526),
          border: Border(top: BorderSide(color: Color(0xFF1E1442), width: 1)),
        ),
        child: Row(
          children: [
            Expanded(child: _navItem(Icons.home_filled, 'Home', 0)),
            Expanded(child: _navItem(Icons.assignment_outlined, 'Tasks', 1)),
            const Expanded(child: SizedBox()), // Center gap for FloatingActionButton
            Expanded(child: _navItem(Icons.people_outline_rounded, 'Students', 2)),
            Expanded(child: _navItem(Icons.settings_outlined, 'Settings', 3)),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int destination) {
    final selected = _index == destination;
    return InkWell(
      onTap: () => setState(() => _index = destination),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24,
            color: selected ? const Color(0xFF8B5CF6) : const Color(0xFF64748B),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              color: selected ? const Color(0xFF8B5CF6) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

// 1. Teacher Home Screen (Screenshot 1)
class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    final completedCount = p.doneCount;
    final pendingCount = p.total - completedCount;

    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top 2 Metric Cards (Completed & Pending) matching Screenshot 1
              Row(
                children: [
                  Expanded(
                    child: _darkMetricCard(
                      icon: Icons.check_circle_rounded,
                      iconColor: const Color(0xFF10B981),
                      iconBg: const Color(0xFF064E3B),
                      value: '$completedCount',
                      label: 'Completed',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _darkMetricCard(
                      icon: Icons.assignment_late_rounded,
                      iconColor: const Color(0xFFEF4444),
                      iconBg: const Color(0xFF7F1D1D),
                      value: '${pendingCount < 0 ? 0 : pendingCount}',
                      label: 'Pending',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Recent Assignments Header matching Screenshot 1
              const Text(
                'Recent Assignments',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),

              // Assignments Container matching Screenshot 1
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF11082C),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF1E1442)),
                ),
                child: Center(
                  child: Text(
                    p.all.isEmpty
                        ? 'Nothing assigned yet. Tap + to assign a task.'
                        : 'Total ${p.total} tasks assigned to students.',
                    style: const TextStyle(
                      color: Color(0xFF8B85AC),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              if (p.all.isNotEmpty) ...[
                const SizedBox(height: 16),
                for (final t in p.all) TaskTile(task: t),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _darkMetricCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF11082C),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF1E1442)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF8B85AC),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// 2. Assign Task Screen matching Screenshot 2
class TeacherAssignTaskScreen extends StatefulWidget {
  const TeacherAssignTaskScreen({super.key});

  @override
  State<TeacherAssignTaskScreen> createState() => _TeacherAssignTaskScreenState();
}

class _TeacherAssignTaskScreenState extends State<TeacherAssignTaskScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  String _assignTo = 'All students';
  String _subject = 'CSE';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  int _priority = 1; // 0 Low, 1 Medium, 2 High
  bool _saving = false;

  final List<String> _assignOptions = ['All students', 'Software Engineering Class', 'Computer Science Batch'];
  final List<String> _subjects = ['CSE', 'Software Engineering', 'Computer Science', 'Mathematics', 'Physics'];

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

  Future<void> _saveTask() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter task title')),
      );
      return;
    }
    setState(() => _saving = true);
    final p = context.read<TaskProvider>();
    final ok = await p.add(Task(
      id: '',
      title: title,
      description: _notesController.text.trim(),
      subject: _subject,
      dueDate: _dueDate,
      priority: _priority,
      isDone: false,
      createdAt: DateTime.now(),
    ));

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task assigned to students! 🚀'), backgroundColor: Color(0xFF10B981)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF07021A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Assign Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Title *
            const Text('Task Title *', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            _inputBox(
              child: TextField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                decoration: const InputDecoration(
                  hintText: 'e.g. flutter project',
                  hintStyle: TextStyle(color: Color(0xFF64748B)),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Assign to
            const Text('Assign to', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            _inputBox(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _assignTo,
                  dropdownColor: const Color(0xFF11082C),
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: _assignOptions
                      .map((opt) => DropdownMenuItem(
                            value: opt,
                            child: Text(opt, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _assignTo = v!),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Subject
            const Text('Subject', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            _inputBox(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _subject,
                  dropdownColor: const Color(0xFF11082C),
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: _subjects
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _subject = v!),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Due Date & Time
            const Text('Due Date & Time', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDueDate,
                    borderRadius: BorderRadius.circular(16),
                    child: _inputBox(
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, color: Colors.white70, size: 18),
                          const SizedBox(width: 8),
                          Text(DateFormat('MMM d, yyyy').format(_dueDate), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _pickDueDate,
                    borderRadius: BorderRadius.circular(16),
                    child: _inputBox(
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_rounded, color: Colors.white70, size: 18),
                          const SizedBox(width: 8),
                          Text(DateFormat('h:mm a').format(_dueDate), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Priority Pill Selector matching Screenshot 2
            const Text('Priority', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF11082C),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E1442)),
              ),
              child: Row(
                children: [
                  Expanded(child: _priorityPill(0, 'Low')),
                  Expanded(child: _priorityPill(1, '✓ Medium')),
                  Expanded(child: _priorityPill(2, 'High')),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Notes (Optional)
            const Text('Notes (Optional)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            _inputBox(
              child: TextField(
                controller: _notesController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  hintText: 'Add some notes...',
                  hintStyle: TextStyle(color: Color(0xFF64748B)),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Save Task Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _saving ? null : _saveTask,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Assign Task', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)),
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
        color: const Color(0xFF11082C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E1442)),
      ),
      child: child,
    );
  }

  Widget _priorityPill(int value, String label) {
    final selected = _priority == value;
    return GestureDetector(
      onTap: () => setState(() => _priority = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF22164D) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: selected ? Border.all(color: const Color(0xFF6366F1), width: 1.5) : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF8B85AC),
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// 3. Student Progress Screen matching Screenshot 3
class TeacherStudentProgressScreen extends StatelessWidget {
  const TeacherStudentProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final students = [
      {'name': 'Anamul Haque', 'email': 'student@studybuddy.app', 'tasks': '1/6 tasks', 'progress': 0.17, 'percent': '17%'},
      {'name': 'anamul hoque', 'email': 'student1234@gmail.com', 'tasks': '0/2 tasks', 'progress': 0.0, 'percent': '0%'},
      {'name': 'Md.Anamul Haque', 'email': 'student@gmail.com', 'tasks': '0/4 tasks', 'progress': 0.0, 'percent': '0%'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Text(
                'Student Progress',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: students.length,
                itemBuilder: (ctx, i) {
                  final s = students[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11082C),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF1E1442)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(s['name'] as String, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                            const Spacer(),
                            Text(s['percent'] as String, style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 14, fontWeight: FontWeight.w900)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text('${s['email']} • ${s['tasks']}', style: const TextStyle(color: Color(0xFF8B85AC), fontSize: 12)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: s['progress'] as double,
                            minHeight: 6,
                            backgroundColor: const Color(0xFF22164D),
                            color: const Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 4. Teacher Settings Screen matching Screenshot 4
class TeacherSettingsScreen extends StatefulWidget {
  const TeacherSettingsScreen({super.key});

  @override
  State<TeacherSettingsScreen> createState() => _TeacherSettingsScreenState();
}

class _TeacherSettingsScreenState extends State<TeacherSettingsScreen> {
  String _themeMode = 'Dark';

  @override
  Widget build(BuildContext context) {
    final user = supabase.Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'teacher12345@gmail.com';
    final metaName = user?.userMetadata?['full_name'] as String?;
    final name = (metaName != null && metaName.isNotEmpty) ? metaName : 'anamul';

    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Settings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 20),

              // User Card matching Screenshot 4
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF11082C),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF1E1442)),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: const Color(0xFF6366F1),
                      child: Text(name[0].toUpperCase(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                    ),
                    const SizedBox(height: 12),
                    Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(email, style: const TextStyle(fontSize: 13, color: Color(0xFF8B85AC), fontWeight: FontWeight.w500)),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFF1E1442), borderRadius: BorderRadius.circular(12)),
                          child: const Text('Teacher', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFF1E1442), borderRadius: BorderRadius.circular(12)),
                          child: const Text('ID not uploaded', style: TextStyle(color: Color(0xFF8B85AC), fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // App Theme Selector matching Screenshot 4
              const Text('App Theme', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF11082C),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1E1442)),
                ),
                child: Row(
                  children: [
                    Expanded(child: _themeOption('Light', Icons.wb_sunny_outlined)),
                    Expanded(child: _themeOption('Dark', Icons.check_rounded)),
                    Expanded(child: _themeOption('System', Icons.phone_android_rounded)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Logout Button matching Screenshot 4
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await supabase.Supabase.instance.client.auth.signOut();
                    if (!context.mounted) return;
                    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout, color: Color(0xFFEF4444), size: 18),
                  label: const Text('Logout', style: TextStyle(color: Color(0xFFEF4444), fontSize: 15, fontWeight: FontWeight.w900)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1E1442)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeOption(String label, IconData icon) {
    final selected = _themeMode == label;
    return GestureDetector(
      onTap: () => setState(() => _themeMode = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF22164D) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: selected ? Colors.white : const Color(0xFF8B85AC)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w900 : FontWeight.w600, color: selected ? Colors.white : const Color(0xFF8B85AC), fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class TeacherAssignedTasksScreen extends StatelessWidget {
  const TeacherAssignedTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF07021A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF07021A),
        title: const Text('Assigned Class Tasks', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: p.all.isEmpty
          ? const Center(child: Text('No tasks assigned yet.', style: TextStyle(color: Color(0xFF8B85AC))))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: p.all.length,
              itemBuilder: (_, i) => TaskTile(task: p.all[i]),
            ),
    );
  }
}
