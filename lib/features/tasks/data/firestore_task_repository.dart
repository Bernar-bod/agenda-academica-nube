import 'package:cloud_firestore/cloud_firestore.dart';

import 'task.dart';
import 'task_repository.dart';

class FirestoreTaskRepository implements TaskRepository {
  const FirestoreTaskRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  @override
  Stream<TaskSnapshot> watchTasks(String ownerId) {
    // El filtro por ownerId es obligatorio: las reglas de Firestore no
    // permiten leer la colección completa.
    return _tasks.where('ownerId', isEqualTo: ownerId).snapshots().map((snap) {
      final tasks = snap.docs
          .map((doc) => Task.fromMap(doc.id, doc.data()))
          .toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return TaskSnapshot(
        tasks: tasks,
        hasPendingWrites: snap.metadata.hasPendingWrites,
      );
    });
  }

  @override
  Future<void> createTask({
    required String ownerId,
    required String title,
    required DateTime dueDate,
  }) async {
    final doc = _tasks.doc();
    final now = DateTime.now().toUtc();
    await doc.set({
      'id': doc.id,
      'ownerId': ownerId,
      'title': title.trim(),
      'status': TaskStatus.pending.value,
      'dueDate': Timestamp.fromDate(dueDate.toUtc()),
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  @override
  Future<void> setComplete({
    required String taskId,
    required String ownerId,
    required bool complete,
  }) {
    return _tasks.doc(taskId).update({
      'status':
          complete ? TaskStatus.complete.value : TaskStatus.pending.value,
      'updatedAt': Timestamp.fromDate(DateTime.now().toUtc()),
    });
  }

  @override
  Future<void> deleteTask({
    required String taskId,
    required String ownerId,
  }) {
    return _tasks.doc(taskId).delete();
  }

  @override
  Future<void> waitForPendingWrites() => _firestore.waitForPendingWrites();
}
