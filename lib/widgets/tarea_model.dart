/// Modelo simple que representa una tarea dentro del dashboard.
/// Se usa tanto en el StatsWidget (para los totales) como en la
/// lista de tareas mostrada debajo.
class Tarea {
  final String titulo;
  final String escuadra;
  bool completada;
  final DateTime fecha;

  Tarea({
    required this.titulo,
    required this.escuadra,
    required this.fecha,
    this.completada = false,
  });
}