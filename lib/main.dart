import 'package:flutter/material.dart';
import 'widgets/tarea_model.dart';
import 'widgets/stats_widget.dart';
import 'widgets/tarea_card.dart';
import 'widgets/dashboard_watch_page.dart';
import 'services/pin_manager.dart';
import 'services/session_manager.dart';
import 'screens/login_screen.dart';
import 'screens/setup_pin_screen.dart';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  final token = await messaging.getToken();
  print('FCM TOKEN: $token');

  if (token != null) {
    try {
      await http.post(
        Uri.parse('http://192.168.100.25:4000/api/dispositivo/registrar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token}),
      );
    } catch (e) {
      print('Error registrando token: $e');
    }
  }

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Mensaje en foreground: ${message.notification?.title}');
  });

  runApp(const DashboardApp());
}

class DashboardApp extends StatefulWidget {
  const DashboardApp({super.key});

  @override
  State<DashboardApp> createState() => _DashboardAppState();
}

class _DashboardAppState extends State<DashboardApp> {
  final PinManager _pinManager = PinManager();
  bool _cargando = true;
  bool _pinExiste = false;
  bool _autenticado = false;

  @override
  void initState() {
    super.initState();
    _verificarPin();
  }

  Future<void> _verificarPin() async {
    final existe = await _pinManager.isPinSet();
    setState(() { _pinExiste = existe; _cargando = false; });
  }

  void _onLoginExitoso() {
    SessionManager.login();
    setState(() => _autenticado = true);
  }

  void _cerrarSesion() {
    SessionManager.logout();
    setState(() => _autenticado = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard de Tareas',
      debugShowCheckedModeBanner: false,
      home: _cargando
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : !_pinExiste
              ? SetupPinScreen(
                  pinManager: _pinManager,
                  onCreado: () {
                    setState(() => _pinExiste = true);
                    _onLoginExitoso();
                  },
                )
              : !_autenticado
                  ? LoginScreen(pinManager: _pinManager, onSuccess: _onLoginExitoso)
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        // Pantallas pequeñas y cuadradas/redondas ~ tamaño reloj (≤ 400px)
                        final esReloj = constraints.maxWidth <= 400 && constraints.maxHeight <= 400;
                        return esReloj
                            ? DashboardWatchPage(onCerrarSesion: _cerrarSesion)
                            : DashboardPage(onCerrarSesion: _cerrarSesion);
                      },
                    ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  final VoidCallback onCerrarSesion;
  const DashboardPage({super.key, required this.onCerrarSesion});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<Tarea>> _tareasFuture;

  @override
  void initState() {
    super.initState();
    _tareasFuture = _cargarTareas();
  }

  Future<List<Tarea>> _cargarTareas() async {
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
    setState(() { tarea.completada = !tarea.completada; });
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
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: widget.onCerrarSesion,
          ),
        ],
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
                  const Text('Tareas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ...tareas.map((t) => TareaCard(tarea: t, onToggle: () => _toggleTarea(t))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}