import 'package:flutter/material.dart';
import 'tarea_model.dart';

/// Tarjeta individual de tarea. Usa widgets del catálogo:
/// - ListTile (Material components)
/// - Checkbox (Material components / Input)
/// - Card (Material components)
class TareaCard extends StatelessWidget {
  final Tarea tarea;
  final VoidCallback onToggle;

  const TareaCard({super.key, required this.tarea, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Checkbox(
          value: tarea.completada,
          onChanged: (_) => onToggle(),
          shape: const CircleBorder(),
        ),
        title: Text(
          tarea.titulo,
          style: TextStyle(
            decoration: tarea.completada ? TextDecoration.lineThrough : null,
            color: tarea.completada ? Colors.grey : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text('Escuadra: ${tarea.escuadra}'),
        trailing: Text(
          '${tarea.fecha.day}/${tarea.fecha.month}',
          style: const TextStyle(fontSize: 12, color: Colors.black45),
        ),
      ),
    );
  }
}