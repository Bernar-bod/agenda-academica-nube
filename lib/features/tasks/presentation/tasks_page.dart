import 'dart:async';

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/connectivity_banner.dart';
import '../../../core/theme.dart';
import '../data/task.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: const Text(
          '¿Eliminar esta tarea? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar_eliminar'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Al volver la red, esperamos a que Firestore confirme las escrituras
    // que se hicieron mientras el equipo estaba sin conexión.
    ref.listen<AsyncValue<ConnectivityResult>>(connectivityProvider,
        (previous, next) {
      final wasOffline = previous?.value == ConnectivityResult.none;
      final now = next.value;
      if (wasOffline && now != null && now != ConnectivityResult.none) {
        unawaited(ref.read(taskRepositoryProvider).waitForPendingWrites());
      }
    });

    final tasksAsync = ref.watch(tasksProvider(user.uid));
    final repository = ref.read(taskRepositoryProvider);
    final offline =
        ref.watch(connectivityProvider).value == ConnectivityResult.none;

    Future<void> toggle(Task task) async {
      try {
        final op = repository.setComplete(
          taskId: task.id,
          ownerId: user.uid,
          complete: !task.isComplete,
        );
        if (offline) {
          unawaited(op.catchError((Object _) {}));
        } else {
          await op.timeout(const Duration(seconds: 10));
        }
      } catch (error) {
        if (!context.mounted) return;
        _message(
          context,
          'No se pudo actualizar la tarea: $error',
          isError: true,
        );
      }
    }

    Future<void> remove(Task task) async {
      final confirmed = await _confirmDelete(context);
      if (confirmed != true || !context.mounted) return;
      try {
        final op = repository.deleteTask(taskId: task.id, ownerId: user.uid);
        if (offline) {
          unawaited(op.catchError((Object _) {}));
        } else {
          await op.timeout(const Duration(seconds: 10));
        }
      } catch (error) {
        if (!context.mounted) return;
        _message(context, 'No se pudo eliminar la tarea: $error', isError: true);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tareas académicas'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                user.email,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => unawaited(ref.read(authRepositoryProvider).signOut()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('boton_nueva_tarea'),
        onPressed: () => context.go('/tarea/nueva'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          tasksAsync.when(
            data: (snapshot) => ConnectivityBanner(
              hasPendingWrites: snapshot.hasPendingWrites,
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(
                key: Key('cargando_tareas'),
                child: CircularProgressIndicator(),
              ),
              error: (error, _) => Center(
                key: const Key('error_tareas'),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 56, color: AppTheme.error),
                      const SizedBox(height: 12),
                      Text('No se pudieron cargar las tareas: $error',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(tasksProvider(user.uid)),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (snapshot) {
                if (snapshot.tasks.isEmpty) {
                  return const Center(
                    key: Key('sin_tareas'),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.checklist, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('Aún no tienes tareas. Crea la primera 👇'),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  itemCount: snapshot.tasks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final task = snapshot.tasks[index];
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          key: Key('completar_${task.id}'),
                          value: task.isComplete,
                          onChanged: (_) => toggle(task),
                        ),
                        title: Text(
                          task.title,
                          style: task.isComplete
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                        subtitle: Text(
                          'Entrega: ${DateFormat('dd/MM/yyyy').format(task.dueDate)}'
                          '${task.isComplete ? ' · Completa' : ' · Pendiente'}',
                        ),
                        trailing: IconButton(
                          key: Key('eliminar_${task.id}'),
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Eliminar tarea',
                          onPressed: () => remove(task),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

void _message(BuildContext context, String text, {bool isError = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: isError ? AppTheme.error : null,
    ),
  );
}
