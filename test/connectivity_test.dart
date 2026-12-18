import 'dart:async';

import 'package:agenda_academica/app/providers.dart';
import 'package:agenda_academica/features/auth/data/auth_repository.dart';
import 'package:agenda_academica/features/tasks/presentation/tasks_page.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Widget _buildTestApp(
  FakeAuthRepository auth,
  FakeTaskRepository tasks,
  Stream<ConnectivityResult> connectivity,
) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      taskRepositoryProvider.overrideWithValue(tasks),
      connectivityProvider.overrideWith((ref) => connectivity),
    ],
    child: const MaterialApp(home: TasksPage()),
  );
}

FakeAuthRepository _auth() => FakeAuthRepository(
      user: const AppUser(uid: 'uid-a', email: 'estudianteA@ejemplo.com'),
    );

void main() {
  testWidgets('informa de la desconexión y muestra tareas pendientes',
      (tester) async {
    final tasks = FakeTaskRepository(
      tasks: [sampleTask()],
      hasPendingWrites: true,
    );
    await tester.pumpWidget(_buildTestApp(
      _auth(),
      tasks,
      Stream<ConnectivityResult>.value(ConnectivityResult.none),
    ));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Sin conexión: puedes seguir guardando tareas'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sin_tareas')), findsNothing);
  });

  testWidgets('al recuperar la red espera a sincronizar las escrituras',
      (tester) async {
    final controller = StreamController<ConnectivityResult>.broadcast();
    addTearDown(controller.close);
    final tasks = FakeTaskRepository();

    await tester.pumpWidget(_buildTestApp(_auth(), tasks, controller.stream));
    await tester.pumpAndSettle();

    controller.add(ConnectivityResult.none);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Sin conexión'),
      findsOneWidget,
    );

    controller.add(ConnectivityResult.wifi);
    await tester.pumpAndSettle();

    expect(tasks.waitCalls, 1);
  });
}
