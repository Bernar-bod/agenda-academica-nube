import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskStatus { pending, complete }

extension TaskStatusX on TaskStatus {
  String get value => this == TaskStatus.complete ? 'complete' : 'pending';

  static TaskStatus fromString(String? value) =>
      value == 'complete' ? TaskStatus.complete : TaskStatus.pending;
}

class Task {
  const Task({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String title;
  final TaskStatus status;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isComplete => status == TaskStatus.complete;

  static DateTime _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  factory Task.fromMap(String documentId, Map<String, dynamic> map) {
    return Task(
      id: (map['id'] as String?) ?? documentId,
      ownerId: map['ownerId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      status: TaskStatusX.fromString(map['status'] as String?),
      dueDate: _date(map['dueDate']),
      createdAt: _date(map['createdAt']),
      updatedAt: _date(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'ownerId': ownerId,
        'title': title,
        'status': status.value,
        'dueDate': Timestamp.fromDate(dueDate.toUtc()),
        'createdAt': Timestamp.fromDate(createdAt.toUtc()),
        'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
      };
}

/// Resultado de una consulta: datos + metadata de sincronización.
class TaskSnapshot {
  const TaskSnapshot({
    required this.tasks,
    required this.hasPendingWrites,
  });

  final List<Task> tasks;
  final bool hasPendingWrites;
}
