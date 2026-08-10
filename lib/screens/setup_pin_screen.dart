import 'package:flutter/material.dart';
import '../services/pin_manager.dart';

class SetupPinScreen extends StatefulWidget {
  final PinManager pinManager;
  final VoidCallback onCreado;

  const SetupPinScreen({super.key, required this.pinManager, required this.onCreado});

  @override
  State<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends State<SetupPinScreen> {
  int paso = 1;
  String primerPin = '';
  String pinActual = '';
  bool error = false;

  void _agregar(String d) {
    if (pinActual.length < 6) setState(() { pinActual += d; error = false; });
  }

  void _borrar() {
    if (pinActual.isNotEmpty) setState(() { pinActual = pinActual.substring(0, pinActual.length - 1); error = false; });
  }

  Future<void> _confirmar() async {
    if (pinActual.length < 4) return;

    if (paso == 1) {
      setState(() { primerPin = pinActual; pinActual = ''; paso = 2; });
    } else if (pinActual == primerPin) {
      await widget.pinManager.setPin(pinActual);
      widget.onCreado();
    } else {
      setState(() { error = true; pinActual = ''; paso = 1; primerPin = ''; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mensaje = error
        ? 'No coincide, intenta de nuevo'
        : (paso == 1 ? 'Crea tu PIN (4-6 dígitos)' : 'Confirma tu PIN');

    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(mensaje, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: error ? Colors.red : Colors.black87)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Icon(
                      i < pinActual.length ? Icons.circle : Icons.circle_outlined,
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