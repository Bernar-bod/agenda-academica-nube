import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/theme.dart';
import '../../../core/validators.dart';

class TaskFormPage extends ConsumerStatefulWidget {
  const TaskFormPage({super.key});

  @override
  ConsumerState<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends ConsumerState<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  DateTime _dueDate = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Selecciona la fecha límite',
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Inicia sesión para guardar tareas')),
      );
      return;
    }

    final offline =
        ref.read(connectivityProvider).value == ConnectivityResult.none;
    setState(() => _saving = true);

    try {
      final save = ref.read(taskRepositoryProvider).createTask(
            ownerId: uid,
            title: _titleController.text,
            dueDate: _dueDate,
          );
      if (offline) {
        // Firestore encola la escritura en caché local; el Future puede no
        // completarse hasta que vuelva la red, así que no bloqueamos la UI.
        unawaited(save.catchError((Object _) {}));
      } else {
        await save.timeout(const Duration(seconds: 10));
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      final message = offline
          ? 'Tarea guardada localmente. Se sincronizará al recuperar conexión.'
          : 'Tarea creada correctamente';
      _goBack();
      messenger?.showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text('No se pudo guardar: $error'),
          backgroundColor: AppTheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva tarea')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Registra una actividad pendiente',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  key: const Key('campo_titulo'),
                  controller: _titleController,
                  maxLength: 120,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Título de la tarea',
                    hintText: 'Ej.: Entregar informe de cloud computing',
                    prefixIcon: Icon(Icons.assignment_outlined),
                    alignLabelWithHint: true,
                  ),
                  validator: validateTaskTitle,
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha límite',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(DateFormat('dd/MM/yyyy').format(_dueDate)),
                  ),
                ),
                const SizedBox(height: 32),
                if (_saving)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  ElevatedButton.icon(
                    key: const Key('boton_guardar'),
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Guardar tarea'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('boton_volver_tareas'),
                    onPressed: _goBack,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Volver a mis tareas'),
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Si no hay red, la tarea se guarda en la caché local y se '
                  'sincroniza automáticamente al recuperar conexión.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
