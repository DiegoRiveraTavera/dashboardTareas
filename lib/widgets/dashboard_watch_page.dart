import 'package:flutter/material.dart';

class DashboardWatchPage extends StatelessWidget {
  final VoidCallback onCerrarSesion;
  const DashboardWatchPage({super.key, required this.onCerrarSesion});

  @override
  Widget build(BuildContext context) {
    const total = 6;
    const completadas = 2;
    const progreso = completadas / total;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$completadas/$total',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                const Text('Tareas completadas', style: TextStyle(fontSize: 9), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(value: progreso, strokeWidth: 3),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 30,
                  height: 30,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.logout, size: 15),
                    tooltip: 'Cerrar sesión',
                    onPressed: onCerrarSesion,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}