// Validaciones compartidas por la interfaz.
// La autoridad real es el servidor: las reglas de Firestore repiten estas
// comprobaciones para que ocultar un campo en la UI no proteja los datos.

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Escribe tu correo electrónico';
  final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!emailPattern.hasMatch(email)) return 'Escribe un correo válido';
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Escribe tu contraseña';
  if (password.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
  return null;
}

String? validateTaskTitle(String? value) {
  final title = (value ?? '').trim();
  if (title.isEmpty) return 'El título no puede estar vacío';
  if (title.length > 120) return 'El título no puede superar 120 caracteres';
  return null;
}
