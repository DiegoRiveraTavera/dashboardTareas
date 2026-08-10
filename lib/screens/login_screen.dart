import 'package:flutter/material.dart';
import '../services/pin_manager.dart';

class LoginScreen extends StatefulWidget {
  final PinManager pinManager;
  final VoidCallback onSuccess;

  const LoginScreen({super.key, required this.pinManager, required this.onSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String pin = '';
  bool error = false;

  void _agregar(String d) {
    if (pin.length < 6) setState(() { pin += d; error = false; });
  }

  void _borrar() {
    if (pin.isNotEmpty) setState(() { pin = pin.substring(0, pin.length - 1); error = false; });
  }

  Future<void> _confirmar() async {
    if (pin.length < 4) return;
    final ok = await widget.pinManager.verifyPin(pin);
    if (ok) {
      widget.onSuccess();
    } else {
      setState(() { error = true; pin = ''; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error ? 'PIN incorrecto' : 'Ingresa tu PIN',
                  style: TextStyle(fontSize: 10, color: error ? Colors.red : Colors.black87),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Icon(
                      i < pin.length ? Icons.circle : Icons.circle_outlined,
                      size: 9,
                    ),
                  )),
                ),
                const SizedBox(height: 6),
                _Teclado(onDigito: _agregar, onBorrar: _borrar, onConfirmar: _confirmar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Teclado extends StatelessWidget {
  final void Function(String) onDigito;
  final VoidCallback onBorrar;
  final VoidCallback onConfirmar;

  const _Teclado({required this.onDigito, required this.onBorrar, required this.onConfirmar});

  @override
  Widget build(BuildContext context) {
    final filas = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['⌫', '0', '✓'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: filas.map((fila) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: fila.map((tecla) => Padding(
          padding: const EdgeInsets.all(1.5),
          child: SizedBox(
            width: 26,
            height: 26,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
              ),
              onPressed: () {
                if (tecla == '⌫') { onBorrar(); }
                else if (tecla == '✓') { onConfirmar(); }
                else { onDigito(tecla); }
              },
              child: Text(tecla, style: const TextStyle(fontSize: 9)),
            ),
          ),
        )).toList(),
      )).toList(),
    );
  }
}