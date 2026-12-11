import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _rangeIndex = 0; // 0: Week, 1: Month, 2: Year

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    final completed = p.doneCount;
    final total = p.total;
    final percent = (p.progress * 100).round();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0826), Color(0xFF1E1053), Color(0xFFF5F3FF)],
            stops: [0.0, 0.25, 0.5],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row matching Image 5
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const Icon(Icons.bar_chart_rounded, color: Color(0xFFA78BFA), size: 28),
                          const SizedBox(width: 8),
                          const Text(
                            'Analytics',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Range Pills (This Week, This Month, This Year)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0x22FFFFFF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            _rangePill('This Week', 0),
                            _rangePill('This Month', 1),
                            _rangePill('This Year', 2),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Study Time Card matching Image 5
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Color(0x120D0A30), blurRadius: 18, offset: Offset(0, 6))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE0F2FE),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.access_time_filled_rounded, color: Color(0xFF0284C7), size: 24),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Study Time', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700, fontSize: 13)),
                                  Row(
                                    children: [
                                      Text('14.5h', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                                      SizedBox(width: 6),
                                      Text('⬆ +12%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF10B981))),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _Bar(day: 'Mon', height: 45, active: false),
                              _Bar(day: 'Tue', height: 35, active: false),
                              _Bar(day: 'Wed', height: 50, active: false),
                              _Bar(day: 'Thu', height: 40, active: false),
                              _Bar(day: 'Fri', height: 65, active: false),
                              _Bar(day: 'Sat', height: 55, active: false),
                              _Bar(day: 'Sun', height: 80, active: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Task Progress Card matching Image 5
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Color(0x120D0A30), blurRadius: 18, offset: Offset(0, 6))
                        ],
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 100,
                            height: 100,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox.expand(
                                  child: CircularProgressIndicator(
                                    value: p.progress,
                                    strokeWidth: 11,
                                    backgroundColor: const Color(0xFFF1F5F9),
                                    color: const Color(0xFF10B981),
                                  ),
                                ),
                                Text(
                                  '$percent%',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Task Progress', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700, fontSize: 13)),
                                Text('$percent%', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                                Text('($completed of $total)', style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 8),
                                const Row(
                                  children: [
                                    _DotLabel(color: Color(0xFF10B981), label: 'Completed'),
                                    SizedBox(width: 10),
                                    _DotLabel(color: Color(0xFFF59E0B), label: 'Pending'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Subject Breakup Section matching Image 5
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Color(0x120D0A30), blurRadius: 18, offset: Offset(0, 6))
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Subject Breakup', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                              Spacer(),
                              Text('See All ➔', style: TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.w800, fontSize: 13)),
                            ],
                          ),
                          SizedBox(height: 14),
                          _SubjectBar(name: 'Computer Science', pct: '40%', val: 0.40, color: Color(0xFF6D28D9)),
                          SizedBox(height: 12),
                          _SubjectBar(name: 'Mathematics', pct: '35%', val: 0.35, color: Color(0xFF10B981)),
                          SizedBox(height: 12),
                          _SubjectBar(name: 'Others', pct: '25%', val: 0.25, color: Color(0xFFF59E0B)),
                        ],
                      ),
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

  Widget _rangePill(String label, int index) {
    final selected = _rangeIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _rangeIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF7C3AED) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: selected ? Colors.white : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.day, required this.height, required this.active});
  final String day;
  final double height;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 20,
          height: height,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF7C3AED) : const Color(0xFF8B5CF6).withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? const Color(0xFF7C3AED) : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}

class _DotLabel extends StatelessWidget {
  const _DotLabel({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
      ],
    );
  }
}

class _SubjectBar extends StatelessWidget {
  const _SubjectBar({required this.name, required this.pct, required this.val, required this.color});
  final String name;
  final String pct;
  final double val;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E1B4B))),
            const Spacer(),
            Text(pct, style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: val,
            minHeight: 8,
            backgroundColor: const Color(0xFFF1F5F9),
            color: color,
          ),
        ),
      ],
    );
  }
}
