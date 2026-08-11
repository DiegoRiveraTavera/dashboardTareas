import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DashboardWatchPage extends StatefulWidget {
  final VoidCallback onCerrarSesion;
  const DashboardWatchPage({super.key, required this.onCerrarSesion});

  @override
  State<DashboardWatchPage> createState() => _DashboardWatchPageState();
}

class _DashboardWatchPageState extends State<DashboardWatchPage> {
  Timer? _timer;
  int _ultimoId = 0;
  String? _notificacion;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _revisarNotificacion());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _revisarNotificacion() async {
  print('Consultando notificación...');
  try {
    final res = await http
        .get(Uri.parse('http://192.168.100.25:4000/api/notificaciones/tecnica'))
        .timeout(const Duration(seconds: 3));
    print('Respuesta: ${res.statusCode} - ${res.body}');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final id = data['id'] as int? ?? 0;
      if (id != 0 && id != _ultimoId) {
        setState(() {
          _ultimoId = id;
          _notificacion = '${data['escuadra']}: ${data['puntos']} pts';
        });
      }
    }
  } catch (e) {
    print('Error consultando notificación: $e');
  }
}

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
                if (_notificacion != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('🏅 $_notificacion', style: const TextStyle(fontSize: 9), textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 6),
                ],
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
                    onPressed: widget.onCerrarSesion,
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