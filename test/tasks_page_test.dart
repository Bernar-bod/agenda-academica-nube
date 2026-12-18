import 'dart:async';

import 'package:agenda_academica/app/providers.dart';
import 'package:agenda_academica/features/auth/data/auth_repository.dart';
import 'package:agenda_academica/features/tasks/presentation/tasks_page.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Widget _buildTestApp(FakeAuthRepository auth, FakeTaskRepository tasks) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      taskRepositoryProvider.overrideWithValue(tasks),
      connectivityProvider.overrideWith(
        (ref) => Stream<ConnectivityResult>.value(ConnectivityResult.wifi),
      ),
    ],
    child: const MaterialApp(home: TasksPage()),
  );
}

void main() {
  testWidgets('muestra solo las tareas del usuario autenticado', (tester) async {
    final auth = FakeAuthRepository(
      user: const AppUser(uid: 'uid-a', email: 'estudianteA@ejemplo.com'),
    );
    final tasks = FakeTaskRepository(tasks: [
      sampleTask(title: 'Tarea de A'),
      sampleTask(id: 'tarea-2', ownerId: 'uid-b', title: 'Tarea privada de B'),
    ]);

    await tester.pumpWidget(_buildTestApp(auth, tasks));
    await tester.pumpAndSettle();

    expect(find.text('Tarea de A'), findsOneWidget);
    expect(find.text('Tarea privada de B'), findsNothing);
  });

  testWidgets('muestra estado vacío', (tester) async {
    final auth = FakeAuthRepository(
      user: const AppUser(uid: 'uid-a', email: 'estudianteA@ejemplo.com'),
    );
    await tester.pumpWidget(_buildTestApp(auth, FakeTaskRepository()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sin_tareas')), findsOneWidget);
  });

  testWidgets('pide confirmación antes de eliminar', (tester) async {
    final auth = FakeAuthRepository(
      user: const AppUser(uid: 'uid-a', email: 'estudianteA@ejemplo.com'),
    );
    final tasks = FakeTaskRepository(tasks: [sampleTask()]);
    await tester.pumpWidget(_buildTestApp(auth, tasks));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('eliminar_tarea-1')));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar esta tarea? Esta acción no se puede deshacer.'),
        findsOneWidget);

    await tester.tap(find.byKey(const Key('confirmar_eliminar')));
    await tester.pumpAndSettle();
    expect(tasks.deleteCalls, 1);
  });

  testWidgets('cambia una tarea a completa', (tester) async {
    final auth = FakeAuthRepository(
      user: const AppUser(uid: 'uid-a', email: 'estudianteA@ejemplo.com'),
    );
    final tasks = FakeTaskRepository(tasks: [sampleTask()]);
    await tester.pumpWidget(_buildTestApp(auth, tasks));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('completar_tarea-1')));
    await tester.pumpAndSettle();

    expect(tasks.completeCalls, 1);
  });
}
