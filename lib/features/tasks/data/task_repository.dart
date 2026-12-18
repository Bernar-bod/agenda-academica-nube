import 'task.dart';

/// Contrato del repositorio. Permite sustituir Firestore por un fake en tests.
abstract interface class TaskRepository {
  Stream<TaskSnapshot> watchTasks(String ownerId);

  Future<void> createTask({
    required String ownerId,
    required String title,
    required DateTime dueDate,
  });

  Future<void> setComplete({
    required String taskId,
    required String ownerId,
    required bool complete,
  });

  Future<void> deleteTask({
    required String taskId,
    required String ownerId,
  });

  /// Espera a que el backend confirme las escrituras locales pendientes.
  Future<void> waitForPendingWrites();
}
