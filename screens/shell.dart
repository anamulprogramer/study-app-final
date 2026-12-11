import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import 'analytics_screen.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'task_form_screen.dart';
import 'task_list_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<TaskProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomeScreen(),
      CalendarScreen(),
      TaskListScreen(),
      AnalyticsScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: 70,
        height: 70,
        child: FloatingActionButton(
          heroTag: 'shellAdd',
          elevation: 8,
          backgroundColor: const Color(0xFF672BD2),
          shape: const CircleBorder(),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TaskFormScreen()),
          ),
          child: const Icon(Icons.add_rounded, size: 36, color: Colors.white),
        ),
      ),
      bottomNavigationBar: Container(
        height: 84,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Color(0x1F322278),
              blurRadius: 18,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(child: _navItem(Icons.home_rounded, 'Home', 0)),
            Expanded(child: _navItem(Icons.calendar_month_rounded, 'Calendar', 1)),
            const Expanded(child: SizedBox()),
            Expanded(child: _navItem(Icons.bar_chart_rounded, 'Analytics', 3)),
            Expanded(child: _navItem(Icons.settings_rounded, 'Settings', 4)),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int destination) {
    final selected = _index == destination;
    return InkWell(
      onTap: () => setState(() => _index = destination),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 26,
            color: selected ? const Color(0xFF642BD1) : const Color(0xFF686683),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? const Color(0xFF642BD1) : const Color(0xFF686683),
            ),
          ),
          if (selected)
            Container(
              width: 32,
              height: 3,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF642BD1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}
