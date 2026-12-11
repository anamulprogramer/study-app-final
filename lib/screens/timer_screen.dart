import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  static String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final settings = context.watch<SettingsProvider>();
    final pending = context.watch<TaskProvider>().all.where((x) => !x.isDone).toList();
    final selectedTask = pending.any((x) => x.id == timer.taskId)
        ? pending.firstWhere((x) => x.id == timer.taskId).title
        : 'General Study';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0826), Color(0xFF1E1053), Color(0xFF2D1470)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Header Row matching Image 4
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Pomodoro Timer',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(Icons.settings_outlined, color: Colors.white, size: 24),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      // Tomato 🍅 Graphic Container
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: Color(0x1AFFFFFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Text('🍅', style: TextStyle(fontSize: 38)),
                      ),
                      const SizedBox(height: 18),

                      // Timer Progress Ring matching Image 4
                      SizedBox(
                        width: 240,
                        height: 240,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                value: timer.fraction,
                                strokeWidth: 12,
                                backgroundColor: const Color(0x33FFFFFF),
                                color: const Color(0xFFA78BFA),
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _fmt(timer.remaining),
                                  style: const TextStyle(
                                    fontSize: 46,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  timer.focusPhase ? 'Focus Time' : 'Break Time',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Play / Pause Floating Button
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                                    ),
                                    boxShadow: [
                                      BoxShadow(color: Color(0x556D28D9), blurRadius: 12, offset: Offset(0, 4))
                                    ],
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      timer.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                    onPressed: timer.running ? timer.pause : timer.start,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Task Selector Pill matching Image 4
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0x28FFFFFF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_note_rounded, color: Color(0xFFC4B5FD), size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Task: $selectedTask',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Duration Preset Buttons matching Image 4
                      Row(
                        children: [
                          Expanded(
                            child: _presetCard(
                              label: 'Focus',
                              time: '${settings.focusMinutes}m',
                              active: timer.focusPhase,
                              onTap: () {
                                timer.reset();
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _presetCard(
                              label: 'Short Break',
                              time: '${settings.breakMinutes}m',
                              active: !timer.focusPhase,
                              onTap: () {
                                timer.reset();
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _presetCard(
                              label: 'Long Break',
                              time: '15m',
                              active: false,
                              onTap: () {},
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Bottom Trophy Card matching Image 4
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0x1FFFFFFF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('🏆', style: TextStyle(fontSize: 24)),
                            SizedBox(width: 10),
                            Text(
                              "You're doing great!",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _presetCard({
    required String label,
    required String time,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF6D28D9) : const Color(0x18FFFFFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? const Color(0xFFA78BFA) : Colors.white12,
            width: active ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              time,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
