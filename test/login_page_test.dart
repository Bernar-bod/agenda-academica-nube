import 'package:agenda_academica/app/providers.dart';
import 'package:agenda_academica/features/auth/presentation/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Widget _buildTestApp(FakeAuthRepository auth) {
  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(auth)],
    child: const MaterialApp(home: LoginPage()),
  );
}

void main() {
  testWidgets('rechaza credenciales vacías con mensajes claros', (tester) async {
    final auth = FakeAuthRepository();
    await tester.pumpWidget(_buildTestApp(auth));

    await tester.tap(find.byKey(const Key('boton_ingresar')));
    await tester.pump();

    expect(find.text('Escribe tu correo electrónico'), findsOneWidget);
    expect(find.text('Escribe tu contraseña'), findsOneWidget);
    expect(auth.signInCalls, 0);
  });

  testWidgets('inicia sesión con la cuenta A', (tester) async {
    final auth = FakeAuthRepository();
    await tester.pumpWidget(_buildTestApp(auth));

    await tester.enterText(
      find.byKey(const Key('campo_correo')),
      'estudianteA@ejemplo.com',
    );
    await tester.enterText(
      find.byKey(const Key('campo_contrasena')),
      'clave123',
    );
    await tester.tap(find.byKey(const Key('boton_ingresar')));
    await tester.pumpAndSettle();

    expect(auth.signInCalls, 1);
    expect(auth.user?.uid, 'uid-a');
  });

  testWidgets('muestra error de autenticación', (tester) async {
    final auth = FakeAuthRepository(failSignIn: true);
    await tester.pumpWidget(_buildTestApp(auth));

    await tester.enterText(
      find.byKey(const Key('campo_correo')),
      'estudianteA@ejemplo.com',
    );
    await tester.enterText(
      find.byKey(const Key('campo_contrasena')),
      'clave123',
    );
    await tester.tap(find.byKey(const Key('boton_ingresar')));
    await tester.pumpAndSettle();

    expect(
      find.text('Correo o contraseña incorrectos'),
      findsOneWidget,
    );
  });
}
