import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import 'theme.dart';

class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key, this.hasPendingWrites = false});

  final bool hasPendingWrites;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection =
        ref.watch(connectivityProvider).value ?? ConnectivityResult.none;

    if (connection == ConnectivityResult.none) {
      return _Banner(
        color: AppTheme.accent,
        icon: Icons.cloud_off,
        text: 'Sin conexión: puedes seguir guardando tareas; se sincronizarán '
            'al recuperar la red.',
      );
    }
    if (hasPendingWrites) {
      return const _Banner(
        color: AppTheme.primary,
        icon: Icons.sync,
        text: 'Cambios pendientes de sincronización…',
      );
    }
    return const SizedBox.shrink();
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.color,
    required this.icon,
    required this.text,
  });

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
