class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.dueDate,
    required this.priority,
    required this.isDone,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime dueDate;
  final int priority; // 0 low, 1 medium, 2 high
  final bool isDone;
  final DateTime createdAt;

  static const priorityLabels = ['Low', 'Medium', 'High'];
  String get priorityLabel => priorityLabels[priority.clamp(0, 2)];
  bool get isOverdue => !isDone && dueDate.isBefore(DateTime.now());

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        title: j['title'] as String,
        description: (j['description'] ?? '') as String,
        subject: (j['subject'] ?? 'General') as String,
        dueDate: DateTime.parse(j['due_date'] as String).toLocal(),
        priority: (j['priority'] as num).toInt(),
        isDone: j['is_done'] as bool,
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
      );

  /// Writable columns only (id, user_id, created_at are server-owned).
  Map<String, dynamic> toWritable() => {
        'title': title,
        'description': description,
        'subject': subject,
        'due_date': dueDate.toUtc().toIso8601String(),
        'priority': priority,
        'is_done': isDone,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        ...toWritable(),
        'created_at': createdAt.toUtc().toIso8601String(),
      };

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    DateTime? dueDate,
    int? priority,
    bool? isDone,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        subject: subject ?? this.subject,
        dueDate: dueDate ?? this.dueDate,
        priority: priority ?? this.priority,
        isDone: isDone ?? this.isDone,
        createdAt: createdAt,
      );
}
