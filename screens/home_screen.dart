import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/avatars.dart';
import '../widgets/task_tile.dart';
import 'analytics_screen.dart';
import 'settings_screen.dart';
import 'task_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _formatName(String raw) {
    if (raw.isEmpty) return 'Md Anamul Haque';
    var s = raw.replaceAll(RegExp(r'\d+'), '').replaceAll('swe', '');
    if (s.toLowerCase() == 'mdanamulhaque' || s.toLowerCase() == 'anamulhaque') {
      return 'Md Anamul Haque';
    }
    final words = s.split(RegExp(r'(?=[A-Z])|_|\s+')).where((w) => w.isNotEmpty).toList();
    if (words.length > 1) {
      return words.map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');
    }
    return s[0].toUpperCase() + s.substring(1);
  }

  void _showProfileSheet(BuildContext context) {
    final user = supabase.Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'student@studybuddy.com';
    final metaName = user?.userMetadata?['full_name'] as String?;
    final role = user?.userMetadata?['role'] as String? ?? 'Student';
    final rawName = (metaName != null && metaName.isNotEmpty)
        ? metaName
        : (email.isNotEmpty ? email.split('@').first : 'Anamul Haque');
    final name = _formatName(rawName);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, color: Color(0xFF7C3AED), size: 28),
                const SizedBox(width: 8),
                const Text('User Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
              ],
            ),
            const Divider(height: 20),
            const StudentThumbsUpAvatar(height: 100),
            const SizedBox(height: 12),
            Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
            const SizedBox(height: 2),
            Text(email, style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Role: ${role[0].toUpperCase()}${role.substring(1)}',
                style: const TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Close Profile', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.school_rounded, color: Color(0xFF7C3AED), size: 30),
                  const SizedBox(width: 10),
                  const Text(
                    'StudyBuddy Menu',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B)),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 16),

              _menuTile(context, Icons.person_outline_rounded, 'User Profile', () {
                Navigator.of(context).pop();
                _showProfileSheet(context);
              }),

              _menuTile(context, Icons.task_alt_rounded, 'My Tasks', () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TaskListScreen()),
                );
              }),

              _menuTile(context, Icons.bar_chart_rounded, 'Analytics & Stats', () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                );
              }),

              _menuTile(context, Icons.settings_outlined, 'App Settings', () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('App Settings')),
                      body: const SettingsScreen(),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await supabase.Supabase.instance.client.auth.signOut();
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFECDD3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _menuTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Icon(icon, color: const Color(0xFF7C3AED)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1E1B4B))),
      trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
      onTap: onTap,
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.notifications_active_rounded, color: Color(0xFF7C3AED), size: 28),
                  const SizedBox(width: 10),
                  const Text(
                    'Notifications (3)',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B)),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0xFFF3E8FF), shape: BoxShape.circle),
                  child: const Icon(Icons.assignment_turned_in, color: Color(0xFF7C3AED)),
                ),
                title: const Text('Task Due Today!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                subtitle: const Text('Data Structures Exam Prep is due at 10:00 PM'),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0xFFD1FAE5), shape: BoxShape.circle),
                  child: const Icon(Icons.emoji_events, color: Color(0xFF10B981)),
                ),
                title: const Text('Great Job!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                subtitle: const Text('You completed 1 task today. Keep it up!'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    final timer = context.watch<TimerProvider>();

    final user = supabase.Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? '';
    final metaName = user?.userMetadata?['full_name'] as String?;
    final rawName = (metaName != null && metaName.isNotEmpty)
        ? metaName
        : (email.isNotEmpty ? email.split('@').first : 'Anamul Haque');
    final name = _formatName(rawName);

    final totalTasks = p.total;
    final completedTasks = p.doneCount;
    final pendingTasks = totalTasks - completedTasks;
    final studyMinutes = p.todayMinutes;
    final studyHours = (studyMinutes / 60).toStringAsFixed(1);
    final percent = (p.progress * 100).round();

    return Scaffold(
      body: AppGradientBackground(
        isDarkHeader: true,
        child: RefreshIndicator(
          onRefresh: p.load,
          child: CustomScrollView(
            slivers: [
              // Header Section matching Target Design
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: MediaQuery.paddingOf(context).top + 16,
                    bottom: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Navigation Row
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _showMenu(context),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Color(0x28FFFFFF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.school_rounded, color: Color(0xFFA78BFA), size: 28),
                          const SizedBox(width: 6),
                          const Text(
                            'StudyBuddy',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () => _showNotifications(context),
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: Color(0x28FFFFFF),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 24),
                                ),
                                Positioned(
                                  right: 2,
                                  top: 2,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFEF4444),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Text(
                                      '3',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Greeting Header with 3D Character Avatar
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Hello,',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '$name! 👋',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    height: 1.15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Study Smart, Achieve More ✨',
                                  style: TextStyle(
                                    color: Color(0xFFDDD6FE),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // 3D Animated Floating Student Avatar
                          InkWell(
                            onTap: () => _showProfileSheet(context),
                            borderRadius: BorderRadius.circular(24),
                            child: const StudentThumbsUpAvatar(height: 125),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Progress Card with Bullseye Target 🎯 Icon
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0x28FFFFFF),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white24),
                          boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, 6))],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 3))],
                              ),
                              child: const Icon(Icons.track_changes_rounded, color: Color(0xFFEF4444), size: 36),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Keep Going!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    "You're doing great today!",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: LinearProgressIndicator(
                                            value: p.progress,
                                            minHeight: 10,
                                            backgroundColor: Colors.white24,
                                            color: const Color(0xFF10B981),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '$percent%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2x2 Metric Grid matching target image
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (p.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          p.error!,
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                      ),

                    // 2x2 Grid Row 1 (Total Tasks, Completed)
                    Row(
                      children: [
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.assignment_rounded,
                            value: '$totalTasks',
                            label: 'Total Tasks',
                            iconBg: const Color(0xFFF3E8FF),
                            iconColor: const Color(0xFF7C3AED),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.check_circle_rounded,
                            value: '$completedTasks',
                            label: 'Completed',
                            iconBg: const Color(0xFFD1FAE5),
                            iconColor: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 2x2 Grid Row 2 (Pending, Study Time)
                    Row(
                      children: [
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.access_time_filled_rounded,
                            value: '${pendingTasks < 0 ? 0 : pendingTasks}',
                            label: 'Pending',
                            iconBg: const Color(0xFFFFF7ED),
                            iconColor: const Color(0xFFF97316),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.hourglass_top_rounded,
                            value: '${studyHours}h',
                            label: 'Study Time',
                            iconBg: const Color(0xFFE0F2FE),
                            iconColor: const Color(0xFF0284C7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Upcoming Tasks Section
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x120D0A30),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_month_rounded, color: Color(0xFF7C3AED), size: 24),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Upcoming Tasks',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF1E1B4B),
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const TaskListScreen()),
                                  );
                                },
                                child: const Row(
                                  children: [
                                    Text(
                                      'See All',
                                      style: TextStyle(
                                        color: Color(0xFF7C3AED),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF7C3AED)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (p.loading) const LinearProgressIndicator(),
                          if (!p.loading && p.upcoming.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'Nothing due. Add a task using the + button!',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                            ),
                          for (final t in p.upcoming) TaskTile(task: t),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Bottom Grid: Study Progress & Pomodoro Timer
                    Row(
                      children: [
                        // Study Progress Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x120D0A30),
                                  blurRadius: 16,
                                  offset: Offset(0, 5),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.bar_chart_rounded, color: Color(0xFF7C3AED), size: 20),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Study Progress',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1E1B4B),
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Center(
                                  child: SizedBox(
                                    width: 90,
                                    height: 90,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        SizedBox.expand(
                                          child: CircularProgressIndicator(
                                            value: p.progress,
                                            strokeWidth: 10,
                                            backgroundColor: const Color(0xFFF1F5F9),
                                            color: const Color(0xFF10B981),
                                          ),
                                        ),
                                        Text(
                                          '$percent%',
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF1E1B4B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF10B981),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Completed $percent%',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Pomodoro Timer Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x120D0A30),
                                  blurRadius: 16,
                                  offset: Offset(0, 5),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.timer_outlined, color: Color(0xFF7C3AED), size: 20),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Pomodoro Timer',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1E1B4B),
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    _fmt(timer.remaining),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF1E1B4B),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Center(
                                  child: Text(
                                    'Focus Time',
                                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  height: 38,
                                  child: FilledButton.icon(
                                    onPressed: timer.running ? timer.pause : timer.start,
                                    icon: Icon(
                                      timer.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      timer.running ? 'Pause' : 'Start Focus',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF7C3AED),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      padding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconBg,
    required this.iconColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100D0A30),
            blurRadius: 12,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E1B4B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
