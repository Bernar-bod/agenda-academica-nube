import 'dart:async';

import 'package:agenda_academica/features/auth/data/auth_repository.dart';
import 'package:agenda_academica/features/tasks/data/task.dart';
import 'package:agenda_academica/features/tasks/data/task_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.user, this.failSignIn = false});

  AppUser? user;
  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;
  bool failSignIn = false;

  @override
  Stream<AppUser?> authStateChanges() => Stream<AppUser?>.multi((controller) {
        controller.add(user);
      });

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (failSignIn) throw const AuthFailure('Correo o contraseña incorrectos');
    user = AppUser(uid: 'uid-a', email: email.trim());
    return user!;
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    signUpCalls++;
    user = AppUser(uid: 'uid-b', email: email.trim());
    return user!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    user = null;
  }
}

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({List<Task>? tasks, this.hasPendingWrites = false})
      : tasks = tasks ?? <Task>[];

  final List<Task> tasks;
  final bool hasPendingWrites;

  int createCalls = 0;
  int completeCalls = 0;
  int deleteCalls = 0;
  int waitCalls = 0;
  String? lastCreatedTitle;
  String? lastCreatedOwner;

  @override
  Stream<TaskSnapshot> watchTasks(String ownerId) {
    return Stream<TaskSnapshot>.value(
      TaskSnapshot(
        tasks: tasks.where((task) => task.ownerId == ownerId).toList(),
        hasPendingWrites: hasPendingWrites,
      ),
    );
  }

  @override
  Future<void> createTask({
    required String ownerId,
    required String title,
    required DateTime dueDate,
  }) async {
    createCalls++;
    lastCreatedTitle = title;
    lastCreatedOwner = ownerId;
    final now = DateTime.now();
    tasks.add(
      Task(
        id: 'tarea-$createCalls',
        ownerId: ownerId,
        title: title,
        status: TaskStatus.pending,
        dueDate: dueDate,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<void> setComplete({
    required String taskId,
    required String ownerId,
    required bool complete,
  }) async {
    completeCalls++;
  }

  @override
  Future<void> deleteTask({
    required String taskId,
    required String ownerId,
  }) async {
    deleteCalls++;
    tasks.removeWhere((task) => task.id == taskId);
  }

  @override
  Future<void> waitForPendingWrites() async {
    waitCalls++;
  }
}

Task sampleTask({
  String id = 'tarea-1',
  String ownerId = 'uid-a',
  String title = 'Entregar informe',
  TaskStatus status = TaskStatus.pending,
}) {
  final now = DateTime(2026, 12, 21);
  return Task(
    id: id,
    ownerId: ownerId,
    title: title,
    status: status,
    dueDate: now,
    createdAt: now,
    updatedAt: now,
  );
}
