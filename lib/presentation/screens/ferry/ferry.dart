import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo Ferry',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ControlAforoPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ControlAforoPage extends StatefulWidget {
  const ControlAforoPage({super.key});

  @override
  State<ControlAforoPage> createState() => _ControlAforoPageState();
}

class _ControlAforoPageState extends State<ControlAforoPage> {
  final TextEditingController _capacidadController = TextEditingController();
  int _capacidadMaxima = 100;
  int _aforoActual = 0;
  final List<EventoHistorial> _historial = [];

  @override
  void initState() {
    super.initState();
    _capacidadController.text = _capacidadMaxima.toString();
  }

  @override
  void dispose() {
    _capacidadController.dispose();
    super.dispose();
  }

  void _aplicarCapacidad() {
    final nuevaCapacidad = int.tryParse(_capacidadController.text);
    if (nuevaCapacidad != null && nuevaCapacidad > 0) {
      setState(() {
        _capacidadMaxima = nuevaCapacidad;
        if (_aforoActual > _capacidadMaxima) {
          _aforoActual = _capacidadMaxima;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Capacidad máxima establecida: $_capacidadMaxima'),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un número válido'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _modificarAforo(int cantidad) {
    setState(() {
      int nuevoAforo = _aforoActual + cantidad;
      
      if (nuevoAforo < 0) {
        nuevoAforo = 0;
      } else if (nuevoAforo > _capacidadMaxima) {
        nuevoAforo = _capacidadMaxima;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Capacidad máxima alcanzada!'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
      
      if (nuevoAforo != _aforoActual) {
        _historial.insert(
          0,
          EventoHistorial(
            tipo: cantidad > 0 ? TipoEvento.entrada : TipoEvento.salida,
            cantidad: cantidad.abs(),
            aforoAnterior: _aforoActual,
            aforoNuevo: nuevoAforo,
            timestamp: DateTime.now(),
          ),
        );
        _aforoActual = nuevoAforo;
      }
    });
  }

  void _reiniciarAforo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reiniciar Aforo'),
        content: const Text('¿Estás seguro de reiniciar el contador a 0?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _historial.insert(
                  0,
                  EventoHistorial(
                    tipo: TipoEvento.reinicio,
                    cantidad: 0,
                    aforoAnterior: _aforoActual,
                    aforoNuevo: 0,
                    timestamp: DateTime.now(),
                  ),
                );
                _aforoActual = 0;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reiniciar'),
          ),
        ],
      ),
    );
  }

  double _obtenerPorcentaje() {
    return (_aforoActual / _capacidadMaxima) * 100;
  }

  Color _obtenerColorSemaforo() {
    final porcentaje = _obtenerPorcentaje();
    if (porcentaje < 70) {
      return Colors.green;
    } else if (porcentaje < 90) {
      return Colors.amber;
    } else {
      return Colors.red;
    }
  }

  String _obtenerEstadoTexto() {
    final porcentaje = _obtenerPorcentaje();
    if (porcentaje < 70) {
      return 'CAPACIDAD NORMAL';
    } else if (porcentaje < 90) {
      return 'PRECAUCIÓN';
    } else {
      return 'CAPACIDAD MÁXIMA';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Control de Aforo – Ferry Isla Mujeres',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Imagen ilustrativa
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: Image.network(
                'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800&q=80',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.blue.shade100,
                    child: const Center(
                      child: Icon(
                        Icons.directions_boat,
                        size: 80,
                        color: Colors.blue,
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // Campo de capacidad
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Capacidad Máxima',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _capacidadController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                labelText: 'Pasajeros máximos',
                                prefixIcon: Icon(Icons.people),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _aplicarCapacidad,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 20,
                              ),
                            ),
                            child: const Text('Aplicar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Panel de estado
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Card(
                elevation: 3,
                color: _obtenerColorSemaforo().withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Aforo actual
                          Column(
                            children: [
                              Text(
                                _aforoActual.toString(),
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: _obtenerColorSemaforo(),
                                ),
                              ),
                              const Text(
                                'Pasajeros',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          // Semáforo
                          Container(
                            width: 80,
                            height: 120,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildLuzSemaforo(Colors.red),
                                _buildLuzSemaforo(Colors.amber),
                                _buildLuzSemaforo(Colors.green),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _obtenerEstadoTexto(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _obtenerColorSemaforo(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${_obtenerPorcentaje().toStringAsFixed(1)}% de capacidad',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _aforoActual / _capacidadMaxima,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _obtenerColorSemaforo(),
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Botonera de control
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Control de Pasajeros',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildBotonControl('+1', 1, Colors.green, _aforoActual + 1 <= _capacidadMaxima),
                          _buildBotonControl('+2', 2, Colors.green.shade700, _aforoActual + 2 <= _capacidadMaxima),
                          _buildBotonControl('+5', 5, Colors.green.shade900, _aforoActual + 5 <= _capacidadMaxima),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildBotonControl('−1', -1, Colors.orange, _aforoActual >= 1),
                          _buildBotonControl('−5', -5, Colors.orange.shade700, _aforoActual >= 5),
                          _buildBotonReinicio(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Historial de eventos
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Historial de Eventos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_historial.isNotEmpty)
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _historial.clear();
                            });
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Limpiar'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _historial.isEmpty
                        ? const Center(
                            child: Text(
                              'No hay eventos registrados',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _historial.length,
                            separatorBuilder: (context, index) => const Divider(),
                            itemBuilder: (context, index) {
                              final evento = _historial[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: evento.getColor().withOpacity(0.2),
                                  child: Icon(
                                    evento.getIcon(),
                                    color: evento.getColor(),
                                  ),
                                ),
                                title: Text(evento.getDescripcion()),
                                subtitle: Text(
                                  'Aforo: ${evento.aforoAnterior} → ${evento.aforoNuevo}',
                                ),
                                trailing: Text(
                                  '${evento.timestamp.hour.toString().padLeft(2, '0')}:${evento.timestamp.minute.toString().padLeft(2, '0')}:${evento.timestamp.second.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonControl(String label, int valor, Color color, bool habilitado) {
    return ElevatedButton(
      onPressed: habilitado ? () => _modificarAforo(valor) : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: habilitado ? color : Colors.grey.shade300,
        foregroundColor: habilitado ? Colors.white : Colors.grey.shade500,
        disabledBackgroundColor: Colors.grey.shade300,
        disabledForegroundColor: Colors.grey.shade500,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildBotonReinicio() {
    return ElevatedButton.icon(
      onPressed: _reiniciarAforo,
      icon: const Icon(Icons.refresh),
      label: const Text('Reiniciar'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildLuzSemaforo(Color color) {
    final colorActivo = _obtenerColorSemaforo();
    final encendida = color == colorActivo;
    
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: encendida ? color : color.withOpacity(0.3),
        boxShadow: encendida
            ? [
                BoxShadow(
                  color: color.withOpacity(0.6),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
    );
  }
}

enum TipoEvento { entrada, salida, reinicio }

class EventoHistorial {
  final TipoEvento tipo;
  final int cantidad;
  final int aforoAnterior;
  final int aforoNuevo;
  final DateTime timestamp;

  EventoHistorial({
    required this.tipo,
    required this.cantidad,
    required this.aforoAnterior,
    required this.aforoNuevo,
    required this.timestamp,
  });

  String getDescripcion() {
    switch (tipo) {
      case TipoEvento.entrada:
        return 'Entrada de $cantidad pasajero${cantidad > 1 ? 's' : ''}';
      case TipoEvento.salida:
        return 'Salida de $cantidad pasajero${cantidad > 1 ? 's' : ''}';
      case TipoEvento.reinicio:
        return 'Reinicio del contador';
    }
  }

  IconData getIcon() {
    switch (tipo) {
      case TipoEvento.entrada:
        return Icons.person_add;
      case TipoEvento.salida:
        return Icons.person_remove;
      case TipoEvento.reinicio:
        return Icons.refresh;
    }
  }

  Color getColor() {
    switch (tipo) {
      case TipoEvento.entrada:
        return Colors.green;
      case TipoEvento.salida:
        return Colors.orange;
      case TipoEvento.reinicio:
        return Colors.red;
    }
  }
}