import 'dart:async';

import 'package:agenda_academica/app/providers.dart';
import 'package:agenda_academica/features/auth/data/auth_repository.dart';
import 'package:agenda_academica/features/tasks/presentation/task_form_page.dart';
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
        (ref) => Stream<ConnectivityResult>.value(ConnectivityResult.none),
      ),
    ],
    child: const MaterialApp(home: TaskFormPage()),
  );
}

void main() {
  testWidgets('rechaza un título vacío', (tester) async {
    final auth = FakeAuthRepository(
      user: const AppUser(uid: 'uid-a', email: 'estudianteA@ejemplo.com'),
    );
    final tasks = FakeTaskRepository();
    await tester.pumpWidget(_buildTestApp(auth, tasks));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('boton_guardar')));
    await tester.pump();

    expect(find.text('El título no puede estar vacío'), findsOneWidget);
    expect(tasks.createCalls, 0);
  });

  testWidgets('guarda la tarea con el propietario autenticado', (tester) async {
    final auth = FakeAuthRepository(
      user: const AppUser(uid: 'uid-a', email: 'estudianteA@ejemplo.com'),
    );
    final tasks = FakeTaskRepository();
    await tester.pumpWidget(_buildTestApp(auth, tasks));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TaskFormPage)),
    );
    // En la app real, TasksPage ya estaba suscrita a este provider.
    final subscription = container.listen(authStateProvider, (_, _) {});
    await tester.pumpAndSettle();
    expect(container.read(authStateProvider).value?.uid, 'uid-a');
    subscription.close();

    await tester.enterText(
      find.byKey(const Key('campo_titulo')),
      '  Entregar actividad formativa  ',
    );
    await tester.tap(find.byKey(const Key('boton_guardar')));
    await tester.pumpAndSettle();

    expect(tasks.createCalls, 1);
    expect(tasks.lastCreatedOwner, 'uid-a');
    expect(tasks.lastCreatedTitle, '  Entregar actividad formativa  ');
  });
}
