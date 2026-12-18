import 'package:agenda_academica/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateTaskTitle', () {
    test('rechaza título vacío', () {
      expect(validateTaskTitle(''), 'El título no puede estar vacío');
      expect(validateTaskTitle('   '), 'El título no puede estar vacío');
      expect(validateTaskTitle(null), 'El título no puede estar vacío');
    });

    test('rechaza más de 120 caracteres', () {
      expect(validateTaskTitle('x' * 121),
          'El título no puede superar 120 caracteres');
    });

    test('acepta título válido con espacios', () {
      expect(validateTaskTitle('  Estudiar cloud  '), isNull);
    });
  });

  group('credenciales', () {
    test('valida correo y contraseña', () {
      expect(validateEmail('correo'), isNotNull);
      expect(validateEmail('a@b.com'), isNull);
      expect(validatePassword('123'), isNotNull);
      expect(validatePassword('123456'), isNull);
    });
  });
}
