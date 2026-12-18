import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/tasks/data/firestore_task_repository.dart';
import '../features/tasks/data/task.dart';
import '../features/tasks/data/task_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => FirestoreTaskRepository(FirebaseFirestore.instance),
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

final tasksProvider = StreamProvider.family<TaskSnapshot, String>(
  (ref, ownerId) => ref.watch(taskRepositoryProvider).watchTasks(ownerId),
);

/// Estado de conectividad. `none` significa que el equipo está sin red.
final connectivityProvider = StreamProvider<ConnectivityResult>((ref) async* {
  final connectivity = Connectivity();
  final initial = await connectivity.checkConnectivity();
  yield initial.isEmpty ? ConnectivityResult.none : initial.first;

  await for (final results in connectivity.onConnectivityChanged) {
    final online = results.where((r) => r != ConnectivityResult.none);
    yield online.isEmpty ? ConnectivityResult.none : online.first;
  }
});
