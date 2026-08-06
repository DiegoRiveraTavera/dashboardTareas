import 'package:flutter/material.dart';
import 'tarea_model.dart';

/// StatsWidget
/// ------------
/// Widget de estadísticas reutilizable, mencionado por el profesor como
/// referencia (Statswidget.dart). Muestra un resumen numérico de las
/// tareas: total, completadas, pendientes y el porcentaje de avance.
///
/// Se construye sobre widgets del catálogo oficial de Flutter:
/// - Card (Material components)
/// - Row / Column (Layout)
/// - LinearProgressIndicator (Material components)
/// - Text con TextStyle (Text / Styling)
class StatsWidget extends StatelessWidget {
  final List<Tarea> tareas;

  const StatsWidget({super.key, required this.tareas});

  @override
  Widget build(BuildContext context) {
    final total = tareas.length;
    final completadas = tareas.where((t) => t.completada).length;
    final pendientes = total - completadas;
    final progreso = total == 0 ? 0.0 : completadas / total;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen de tareas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _estadistica('Total', total, Colors.blueGrey),
                _estadistica('Completadas', completadas, Colors.green),
                _estadistica('Pendientes', pendientes, Colors.orange),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Progreso general: ${(progreso * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progreso,
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _estadistica(String label, int valor, Color color) {
    return Column(
      children: [
        Text(
          '$valor',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}