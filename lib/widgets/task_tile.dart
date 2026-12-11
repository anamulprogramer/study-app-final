import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, this.onTap});
  final Task task;
  final VoidCallback? onTap;

  static const _tagBg = [
    Color(0xFFE0F2FE), // Low: Light Blue
    Color(0xFFD1FAE5), // Medium: Light Green
    Color(0xFFFFE4E6), // High: Light Red/Pink
  ];

  static const _tagText = [
    Color(0xFF0284C7), // Low: Blue
    Color(0xFF059669), // Medium: Green
    Color(0xFFE11D48), // High: Red
  ];

  @override
  Widget build(BuildContext context) {
    final pIdx = task.priority.clamp(0, 2);
    final isDone = task.isDone;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                // Radio/Checkbox Button
                GestureDetector(
                  onTap: () => context.read<TaskProvider>().toggle(task),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone ? const Color(0xFF7C3AED) : Colors.white,
                      border: Border.all(
                        color: isDone ? const Color(0xFF7C3AED) : const Color(0xFFCBD5E1),
                        width: 2,
                      ),
                    ),
                    child: isDone
                        ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),

                // Title & Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isDone ? const Color(0xFF94A3B8) : const Color(0xFF1E1B4B),
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF7C3AED),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${DateFormat('EEE • h:mm a').format(task.dueDate)} (${task.subject})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: task.isOverdue ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Priority Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: _tagBg[pIdx],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    task.priorityLabel,
                    style: TextStyle(
                      color: _tagText[pIdx],
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
