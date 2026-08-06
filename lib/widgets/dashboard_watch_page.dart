import 'package:flutter/material.dart';

class DashboardWatchPage extends StatelessWidget {
  const DashboardWatchPage({super.key});

  @override
  Widget build(BuildContext context) {
    const total = 6;
    const completadas = 2;
    const progreso = completadas / total;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$completadas/$total',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Tareas completadas',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              CircularProgressIndicator(
                value: progreso,
              ),
            ],
          ),
        ),
      ),
    );
  }
}