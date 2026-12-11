import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  void _open(BuildContext context, [task]) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)));

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    final items = p.visible;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(context),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: p.setQuery,
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: 'Search title or subject', border: OutlineInputBorder()),
          ),
        ),
        SegmentedButton<TaskFilter>(
          segments: const [
            ButtonSegment(value: TaskFilter.all, label: Text('All')),
            ButtonSegment(value: TaskFilter.pending, label: Text('Pending')),
            ButtonSegment(value: TaskFilter.done, label: Text('Done')),
          ],
          selected: {p.filter},
          onSelectionChanged: (s) => p.setFilter(s.first),
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('No tasks'))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final t = items[i];
                    return Dismissible(
                      key: ValueKey(t.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) async {
                        final ok = await p.remove(t.id);
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(p.error ?? 'Delete failed')));
                        }
                      },
                      child: TaskTile(task: t, onTap: () => _open(context, t)),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
