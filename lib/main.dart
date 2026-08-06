import 'package:flutter/material.dart';
import 'package:wear_plus/wear_plus.dart';
import 'widgets/tarea_model.dart';
import 'widgets/stats_widget.dart';
import 'widgets/tarea_card.dart';

void main() {
  runApp(
    const WatchAware(
      child: DashboardApp(),
    ),
  );
}

class DashboardApp extends StatelessWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard de Tareas',
      debugShowCheckedModeBanner: false,
      home: WatchAwareBuilder(
        builder: (context, deviceShape, child) {
          final esReloj = deviceShape != DeviceShape.unknown;

          return esReloj
              ? const DashboardWatchPage()
              : const DashboardPage();
        },
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Future que simula una carga de datos desde un backend (Express/API).
  // Se usa FutureBuilder (widget de la categoría Async del catálogo
  // de Flutter) para mostrar un loader mientras los datos "llegan".
  late Future<List<Tarea>> _tareasFuture;

  @override
  void initState() {
    super.initState();
    _tareasFuture = _cargarTareas();
  }

  Future<List<Tarea>> _cargarTareas() async {
    // Simula latencia de red, como si viniera de tu API Express.
    await Future.delayed(const Duration(milliseconds: 700));
    return [
      Tarea(titulo: 'Subir lista de uniformes', escuadra: 'RRMS', fecha: DateTime(2026, 6, 18), completada: true),
      Tarea(titulo: 'Confirmar pruebas técnicas', escuadra: 'RRMS', fecha: DateTime(2026, 6, 19)),
      Tarea(titulo: 'Registrar pago de cuotas', escuadra: 'ANK', fecha: DateTime(2026, 6, 19), completada: true),
      Tarea(titulo: 'Revisar material de campamento', escuadra: 'ANK', fecha: DateTime(2026, 6, 20)),
      Tarea(titulo: 'Actualizar formación semanal', escuadra: 'ATL', fecha: DateTime(2026, 6, 20)),
      Tarea(titulo: 'Enviar resumen al jefe de tropa', escuadra: 'ATL', fecha: DateTime(2026, 6, 21)),
    ];
  }

  void _toggleTarea(Tarea tarea) {
    setState(() {
      tarea.completada = !tarea.completada;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard de Tareas'),
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
      ),
      body: FutureBuilder<List<Tarea>>(
        future: _tareasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar: ${snapshot.error}'));
          }

          final tareas = snapshot.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatsWidget(tareas: tareas),
                  const SizedBox(height: 24),
                  const Text(
                    'Tareas',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ...tareas.map(
                    (t) => TareaCard(tarea: t, onToggle: () => _toggleTarea(t)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}