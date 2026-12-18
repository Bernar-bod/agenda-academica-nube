import 'package:agenda_academica/features/tasks/data/task.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromMap/toMap conserva los campos y normaliza el estado', () {
    final now = DateTime.utc(2026, 12, 21, 10, 30);
    final task = Task(
      id: 'abc',
      ownerId: 'uid-a',
      title: 'Prueba',
      status: TaskStatus.complete,
      dueDate: now,
      createdAt: now,
      updatedAt: now,
    );

    final restored = Task.fromMap('abc', task.toMap());

    expect(restored.id, 'abc');
    expect(restored.ownerId, 'uid-a');
    expect(restored.title, 'Prueba');
    expect(restored.isComplete, isTrue);
    expect(restored.dueDate.toUtc(), now);
  });

  test('usa el id del documento cuando el mapa no trae id', () {
    final task = Task.fromMap('doc-42', {
      'ownerId': 'uid-b',
      'title': 'Sin id interno',
      'status': 'pending',
      'dueDate': Timestamp.fromDate(DateTime.utc(2026, 12, 21)),
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 20)),
      'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 12, 20)),
    });

    expect(task.id, 'doc-42');
    expect(task.status, TaskStatus.pending);
    expect(task.ownerId, 'uid-b');
  });
}
