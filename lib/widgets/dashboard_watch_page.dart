import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';

class DashboardWatchPage extends StatefulWidget {
  final VoidCallback onCerrarSesion;
  const DashboardWatchPage({super.key, required this.onCerrarSesion});

  @override
  State<DashboardWatchPage> createState() => _DashboardWatchPageState();
}

class _DashboardWatchPageState extends State<DashboardWatchPage> {
  String? _notificacion;

  @override
  void initState() {
    super.initState();
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      setState(() {
        _notificacion = '${message.notification?.title}: ${message.notification?.body}';
      });
    });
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