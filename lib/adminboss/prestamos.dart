import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/prestamo_service.dart';
import 'navbar.dart';

class GestionPrestamosAlmacenScreen extends StatefulWidget {
  const GestionPrestamosAlmacenScreen({Key? key}) : super(key: key);

  @override
  State<GestionPrestamosAlmacenScreen> createState() =>
      _GestionPrestamosAlmacenScreenState();
}

class _GestionPrestamosAlmacenScreenState
    extends State<GestionPrestamosAlmacenScreen> {
  final _svc = PrestamoService();
  final _scroll = ScrollController();
  final _searchController = TextEditingController();
  final String _baseUrl = 'https://gruposat.com.mx/inventarios';
  List<Map<String, dynamic>> _prestamos = [];
  List<Map<String, dynamic>> _prestamosFiltrados = [];
  bool _loading = true;
  String _error = '';
  String _filtroEstado = 'todos';
  String _textoBusqueda = '';

  @override
  void initState() {
    super.initState();
    _cargarPrestamos();
    _searchController.addListener(_filtrarPrestamos);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _cargarPrestamos() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final datos = await _svc.obtenerTodosPrestamos();
      if (mounted) {
        setState(() {
          _prestamos = datos;
          _loading = false;
        });
        _filtrarPrestamos();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al cargar préstamos: $e';
          _loading = false;
        });
      }
    }
  }

  void _filtrarPrestamos() {
    if (!mounted) return;
    setState(() {
      _textoBusqueda = _searchController.text.toLowerCase();
      _prestamosFiltrados = _prestamos.where((prestamo) {
        bool cumpleFiltroEstado = _filtroEstado == 'todos' ||
            (prestamo['estadoentrega'] as String).toLowerCase() == _filtroEstado;
        
        bool cumpleBusqueda = _textoBusqueda.isEmpty ||
            _cumpleCriterioBusqueda(prestamo, _textoBusqueda);
        
        return cumpleFiltroEstado && cumpleBusqueda;
      }).toList();
    });
  }

  bool _cumpleCriterioBusqueda(Map<String, dynamic> prestamo, String busqueda) {
    if (prestamo['idPrestamo'].toString().contains(busqueda)) return true;
    
    final empleado = prestamo['empleado'];
    if (empleado != null) {
      final nombreCompleto = '${empleado['nombreUsuario'] ?? ''} ${empleado['primerApellido'] ?? ''}'.toLowerCase();
      if (nombreCompleto.contains(busqueda)) return true;
      if ((empleado['correo'] ?? '').toLowerCase().contains(busqueda)) return true;
    }
    
    final almacenDestino = prestamo['almacen_destino']?['nombreAlmacen'] ?? prestamo['almacenDestino']?['nombreAlmacen'] ?? '';
    if (almacenDestino.toLowerCase().contains(busqueda)) return true;
    
    final materiales = prestamo['detalles_prestamo'] ?? [];
    for (var detalle in materiales) {
      final material = detalle['material'] ?? {};
      final nombreMaterial = material['nombreMaterial'] ?? material['nombre'] ?? '';
      if (nombreMaterial.toLowerCase().contains(busqueda)) return true;
    }
    
    return false;
  }

  Future<void> _cambiarEstado(int id, String nuevo) async {
    if (mounted) {
      Navigator.of(context).pop();
    }
    
    setState(() => _loading = true);

    try {
      await _svc.cambiarEstado(idPrestamo: id, nuevoEstado: nuevo);

      // Actualiza la lista localmente para reflejar el cambio inmediatamente
      final index = _prestamos.indexWhere((p) => p['idPrestamo'] == id);
      if (index != -1) {
        setState(() {
          _prestamos[index]['estadoentrega'] = nuevo;
          // Si se acepta, inicializamos las guías como nulas si no existen
          if (nuevo == 'aceptado') {
             _prestamos[index].putIfAbsent('guiaEnvio', () => null);
             _prestamos[index].putIfAbsent('guiaDevolucion', () => null);
          }
        });
      }

      _filtrarPrestamos();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Estado cambiado a "$nuevo" con éxito.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cambiar el estado: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _abrirCarpeta(String id) async {
    final uri = Uri.parse('https://drive.google.com/drive/folders/$id');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir la carpeta de Drive.')),
        );
      }
    }
  }

  Future<void> _descargarPdf(String pdfPath) async {
    final String fullUrl = "$_baseUrl/storage/app/public/$pdfPath";
    final Uri uri = Uri.parse(fullUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo abrir el PDF en la URL: $fullUrl')),
        );
      }
    }
  }

  void _mostrarDetalleModal(Map<String, dynamic> prestamo) {
    showDialog(
      context: context,
      builder: (context) => _DetallePrestamoModal(
        prestamo: prestamo,
        onCambiarEstado: _cambiarEstado,
        onAbrirCarpeta: _abrirCarpeta,
        onDescargarPdf: _descargarPdf,
        loading: _loading,
        // Pasamos la función para recargar la lista después de guardar la guía
        onGuiaGuardada: _cargarPrestamos,
      ),
    );
  }

  void _mostrarConfirmacionCerrarSesion() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.logout, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text('Cerrar Sesión'),
            ],
          ),
          content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(context, '/login', (Route<dynamic> route) => false);
              },
              child: const Text('Cerrar Sesión'),
            ),
          ],
        );
      },
    );
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: Container(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: DropdownButton<String>(
            value: _filtroEstado,
            underline: const SizedBox(),
            dropdownColor: Colors.white,
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF1E88E5)),
            onChanged: (value) {
              setState(() => _filtroEstado = value ?? 'todos');
              _filtrarPrestamos();
            },
            items: const [
              DropdownMenuItem(value: 'todos', child: Text('Todos', style: TextStyle(color: Color(0xFF1E88E5)))),
              DropdownMenuItem(value: 'pendiente', child: Text('Pendientes', style: TextStyle(color: Color(0xFF1E88E5)))),
              DropdownMenuItem(value: 'aceptado', child: Text('Aceptados', style: TextStyle(color: Color(0xFF1E88E5)))),
              DropdownMenuItem(value: 'rechazado', child: Text('Rechazados', style: TextStyle(color: Color(0xFF1E88E5)))),
              DropdownMenuItem(value: 'devuelto', child: Text('Devueltos', style: TextStyle(color: Color(0xFF1E88E5)))),
            ],
          ),
        ),
        leadingWidth: 150,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: _mostrarConfirmacionCerrarSesion,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.logout, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 60), // Espacio para la navbar
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar por ID, empleado, almacén o material...',
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF1E88E5)),
                      suffixIcon: _textoBusqueda.isNotEmpty
                          ? IconButton(icon: const Icon(Icons.clear), onPressed: () => _searchController.clear())
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 90,
            child: FloatingActionButton(
              onPressed: _cargarPrestamos,
              backgroundColor: const Color(0xFF1E88E5),
              child: const Icon(Icons.refresh, color: Colors.white),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomBottomNavBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _prestamos.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_error.isNotEmpty) return Center(child: Text(_error, style: const TextStyle(color: Colors.red)));
    if (_prestamosFiltrados.isEmpty) return Center(child: Text('No se encontraron préstamos con los filtros aplicados.'));

    return RefreshIndicator(
      onRefresh: _cargarPrestamos,
      child: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          itemCount: _prestamosFiltrados.length,
          itemBuilder: (_, i) => _buildPrestamoCard(_prestamosFiltrados[i]),
        ),
      ),
    );
  }

  /*Widget _buildPrestamoCard(Map<String, dynamic> prestamo) {
    final estado = (prestamo['estadoentrega'] as String).toLowerCase();
    final empleado = prestamo['empleado'];
    final nombreCompleto = empleado != null ? '${empleado['nombreUsuario'] ?? ''} ${empleado['primerApellido'] ?? ''}'.trim() : 'Usuario desconocido';
    final almacenDestino = prestamo['almacen_destino']?['nombreAlmacen'] ?? prestamo['almacenDestino']?['nombreAlmacen'] ?? 'N/A';
    final materiales = prestamo['detalles_prestamo'] ?? [];
    final materialesMostrar = materiales.take(2).toList();
    final bool tienePdf = prestamo['pdf_path'] != null && (prestamo['pdf_path'] as String).isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _mostrarDetalleModal(prestamo),
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Colors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E88E5),
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'PRÉSTAMO #${prestamo['idPrestamo']}',
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                                  ),
                                  if (estado == 'aceptado' && tienePdf) ...[
                                    const SizedBox(width: 8),
                                    const Icon(Icons.picture_as_pdf, color: Colors.white70, size: 20),
                                  ]
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Solicitado por: $nombreCompleto',
                              style: const TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          _getEstadoLabel(estado),
                          style: TextStyle(color: _colorEstado(estado), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E88E5),
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warehouse, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Destino: $almacenDestino',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _infoColumn(Icons.calendar_today, 'Préstamo:', _fmtDate(prestamo['fechaPrestamo'])),
                          ),
                          Expanded(
                            child: _infoColumn(Icons.calendar_today_outlined, 'Devolución:', prestamo['fechaEntrega'] != null ? _fmtDate(prestamo['fechaEntrega']) : 'Pendiente'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                        if (materialesMostrar.isNotEmpty) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.inventory_2, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Materiales:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    ...materialesMostrar.map<Widget>((detalle) {
                                      final material = detalle['material'] ?? {};
                                      final nombre = material['nombreMaterial'] ?? 'Material';
                                      return Text('• $nombre', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500));
                                    }).toList(),
                                    if (materiales.length > 2)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text('... y ${materiales.length - 2} más',
                                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
*/
Widget _buildPrestamoCard(Map<String, dynamic> prestamo) {
  final estado = (prestamo['estadoentrega'] as String).toLowerCase();
  final empleado = prestamo['empleado'];
  final nombreCompleto = empleado != null ? '${empleado['nombreUsuario'] ?? ''} ${empleado['primerApellido'] ?? ''}'.trim() : 'Usuario desconocido';
  final almacenDestino = prestamo['almacen_destino']?['nombreAlmacen'] ?? prestamo['almacenDestino']?['nombreAlmacen'] ?? 'N/A';
  final materiales = prestamo['detalles_prestamo'] ?? [];
  final materialesMostrar = materiales.take(2).toList();
  final bool tienePdf = prestamo['pdf_path'] != null && (prestamo['pdf_path'] as String).isNotEmpty;

  // <<< INICIO DEL CAMBIO 1: Lógica para verificar materiales ocupados >>>
  // Esta variable será `true` si el préstamo está 'pendiente' y al menos uno
  // de sus materiales tiene el estado 'ocupado'.
  // NOTA: Asegúrate de que la llave 'estado' en el mapa del material sea correcta.
  final bool materialYaEnPrestamo = estado == 'pendiente' &&
      materiales.any((detalle) =>
          (detalle['material']?['estado'] as String?)?.toLowerCase() == 'ocupado');
  // <<< FIN DEL CAMBIO 1 >>>

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    child: Material(
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _mostrarDetalleModal(prestamo),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E88E5),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'PRÉSTAMO #${prestamo['idPrestamo']}',
                                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                                ),
                                if (estado == 'aceptado' && tienePdf) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.picture_as_pdf, color: Colors.white70, size: 20),
                                ]
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Solicitado por: $nombreCompleto',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        _getEstadoLabel(estado),
                        style: TextStyle(color: _colorEstado(estado), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E88E5),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warehouse, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Destino: $almacenDestino',
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // <<< INICIO DEL CAMBIO 2: Widget de advertencia >>>
                    // Si la variable es `true`, muestra este widget de advertencia.
                    if (materialYaEnPrestamo) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12.0),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade400),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Existe un Material que ya esta en prestamo',
                                style: TextStyle(
                                  color: Colors.orange.shade900,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // <<< FIN DEL CAMBIO 2 >>>
                    Row(
                      children: [
                        Expanded(
                          child: _infoColumn(Icons.calendar_today, 'Préstamo:', _fmtDate(prestamo['fechaPrestamo'])),
                        ),
                        Expanded(
                          child: _infoColumn(Icons.calendar_today_outlined, 'Devolución:', prestamo['fechaEntrega'] != null ? _fmtDate(prestamo['fechaEntrega']) : 'Pendiente'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                      if (materialesMostrar.isNotEmpty) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.inventory_2, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Materiales:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  ...materialesMostrar.map<Widget>((detalle) {
                                    final material = detalle['material'] ?? {};
                                    final nombre = material['nombreMaterial'] ?? 'Material';
                                    return Text('• $nombre', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500));
                                  }).toList(),
                                  if (materiales.length > 2)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text('... y ${materiales.length - 2} más',
                                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
  Widget _infoColumn(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        Text(value, style: const TextStyle(fontSize: 15)),
      ],
    );
  }

  String _getEstadoLabel(String estado) {
    switch (estado) {
      case 'pendiente': return 'Pendiente';
      case 'aceptado': return 'Aceptado';
      case 'rechazado': return 'Rechazado';
      case 'devuelto': return 'Devuelto';
      default: return estado.toUpperCase();
    }
  }

  Color _colorEstado(String e) {
    switch (e) {
      case 'pendiente': return Colors.orange;
      case 'aceptado': return Colors.green;
      case 'rechazado': return Colors.red;
      case 'devuelto': return Colors.blue;
      default: return Colors.grey;
    }
  }

  String _fmtDate(String? raw) {
    if (raw == null) return 'N/A';
    try {
      final d = DateTime.parse(raw);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return raw;
    }
  }
}

// =========================================================================
// == INICIO DE CAMBIOS: Convertir el Modal a StatefulWidget para manejar las guías ==
// =========================================================================

class _DetallePrestamoModal extends StatefulWidget {
  final Map<String, dynamic> prestamo;
  final Function(int, String) onCambiarEstado;
  final Function(String) onAbrirCarpeta;
  final Function(String) onDescargarPdf;
  final Future<void> Function() onGuiaGuardada; // Callback para refrescar
  final bool loading;

  const _DetallePrestamoModal({
    required this.prestamo,
    required this.onCambiarEstado,
    required this.onAbrirCarpeta,
    required this.onDescargarPdf,
    required this.onGuiaGuardada,
    required this.loading,
  });

  @override
  State<_DetallePrestamoModal> createState() => _DetallePrestamoModalState();
}

class _DetallePrestamoModalState extends State<_DetallePrestamoModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _guiaEnvioController;
  bool _isSavingGuia = false;

  @override
  void initState() {
    super.initState();
    // Inicializa el controlador con el valor existente o vacío
    _guiaEnvioController = TextEditingController(
      text: widget.prestamo['guiaEnvio'] ?? '',
    );
  }

  @override
  void dispose() {
    _guiaEnvioController.dispose();
    super.dispose();
  }

  Future<void> _guardarGuiaEnvio() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSavingGuia = true);

    try {
      await PrestamoService().actualizarGuiaEnvio(
        idPrestamo: widget.prestamo['idPrestamo'],
        guiaEnvio: _guiaEnvioController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Guía de envío guardada con éxito.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
        await widget.onGuiaGuardada(); // Llama al callback para refrescar la lista
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar la guía: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingGuia = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = (widget.prestamo['estadoentrega'] as String).toLowerCase();
    final empleado = widget.prestamo['empleado'];
    final administrador = widget.prestamo['administrador'];
    final comentario = widget.prestamo['comentarios'] as String?;
    final gdriveFolderId = widget.prestamo['gdrive_folder_id'] as String?;
    final pdfPath = widget.prestamo['pdf_path'] as String?;
    final guiaDevolucion = widget.prestamo['guiaDevolucion'] as String?;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E88E5),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('PRÉSTAMO #${widget.prestamo['idPrestamo']}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (empleado != null) ...[
                        _buildSectionTitle('Información del Solicitante'),
                        const SizedBox(height: 12),
                        _buildInfoCard([
                          _buildInfoRow(Icons.person, 'Nombre', '${empleado['nombreUsuario'] ?? ''} ${empleado['primerApellido'] ?? ''}'.trim()),
                          if (empleado['segundoApellido'] != null && empleado['segundoApellido'].isNotEmpty)
                            _buildInfoRow(Icons.business, 'Empresa', empleado['segundoApellido']),
                          _buildInfoRow(Icons.email, 'Correo', empleado['correo'] ?? '—'),
                          _buildInfoRow(Icons.phone, 'Celular', empleado['celular'] ?? '—'),
                        ]),
                        const SizedBox(height: 20),
                      ],

                      _buildSectionTitle('Detalles del Préstamo'),
                      const SizedBox(height: 12),
                      _buildInfoCard([
                        _buildInfoRow(Icons.warehouse, 'Sede Destino', widget.prestamo['almacen_destino']?['nombreAlmacen'] ?? 'N/A'),
                        _buildInfoRow(Icons.calendar_today, 'Fecha Préstamo', _fmtDate(widget.prestamo['fechaPrestamo'])),
                        if (widget.prestamo['fechaEntrega'] != null)
                          _buildInfoRow(Icons.calendar_today_outlined, 'Fecha Entrega', _fmtDate(widget.prestamo['fechaEntrega'])),
                        if (widget.prestamo['detalles']?.toString().isNotEmpty ?? false)
                          _buildInfoRow(Icons.description, 'Detalles', widget.prestamo['detalles']),
                      ]),
                      const SizedBox(height: 20),

if (widget.prestamo['detalles_prestamo'] != null && widget.prestamo['detalles_prestamo'].isNotEmpty) ...[
  _buildSectionTitle('Materiales Solicitados'),
  const SizedBox(height: 12),
  _buildInfoCard(
    (widget.prestamo['detalles_prestamo'] as List).map<Widget>((detalle) {
      final material = detalle['material'] ?? {};
      
      // 1. Obtener el estado y normalizarlo a minúsculas para una comparación segura
      final String estado = (material['estado'] ?? 'N/D').toString().toLowerCase();
      
      // 2. Determinar el color basado en el texto del estado
      final Color colorEstado;
      if (estado == 'libre') {
        colorEstado = Colors.green;
      } else if (estado == 'ocupado') {
        colorEstado = Colors.red;
      } else {
        colorEstado = Colors.grey; // Un color por defecto para otros estados
      }

      // 3. Construir el widget de la fila usando ListTile para un diseño estándar
      return ListTile(
        leading: const Icon(Icons.inventory_2_outlined, color: Colors.blueGrey),
        title: Text(material['nombreMaterial'] ?? 'Material desconocido'),
        subtitle: Wrap( // Usamos Wrap para que se ajuste si el texto es muy largo
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8.0, // Espacio horizontal entre elementos
          children: [
            Text('Marca: ${material['marcaMaterial'] ?? 'N/D'}'),
            Text('• Serie: ${material['numeroSerie'] ?? 'N/D'}'),
            
            // 4. Widget Chip para mostrar el estado con color
            Chip(
              label: Text(
                material['estado'] ?? 'N/D',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              backgroundColor: colorEstado,
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              visualDensity: VisualDensity.compact, // Hace el chip más pequeño
            ),
          ],
        ),
      );
    }).toList(),
  ),
  const SizedBox(height: 20),
],

                      // --- NUEVA SECCIÓN PARA GUÍAS (SOLO SI ESTÁ ACEPTADO) ---
                      if (estado == 'aceptado') ...[
                        _buildSectionTitle('Guías de Envío y Devolución'),
                        const SizedBox(height: 12),
                        _buildInfoCard([
                          // Campo para editar la Guía de Envío
                          TextFormField(
                            controller: _guiaEnvioController,
                            decoration: const InputDecoration(
                              labelText: 'Guía de Envío',
                              hintText: 'Ingrese el número de guía',
                              prefixIcon: Icon(Icons.local_shipping),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'La guía de envío es obligatoria.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Botón para guardar la Guía de Envío
                          if (_isSavingGuia)
                            const Center(child: CircularProgressIndicator())
                          else
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.save),
                                label: const Text('Guardar Guía de Envío'),
                                onPressed: _guardarGuiaEnvio,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green, foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                          const Divider(height: 32),
                          // Campo para mostrar la Guía de Devolución (solo lectura)
                          _buildInfoRow(
                            Icons.assignment_return, 
                            'Guía de Devolución', 
                            guiaDevolucion ?? 'Pendiente de registro por el empleado'
                          ),
                        ]),
                        const SizedBox(height: 20),
                      ],

                      if (comentario != null && comentario.isNotEmpty) ...[
                        _buildSectionTitle('Comentario de Entrega'),
                        const SizedBox(height: 12),
                        _buildInfoCard([_buildInfoRow(Icons.comment_outlined, 'Nota del empleado', comentario)]),
                        const SizedBox(height: 20),
                      ],

                      if (administrador != null) ...[
                        _buildSectionTitle('Autorización'),
                        const SizedBox(height: 12),
                        _buildInfoCard([
                          _buildInfoRow(Icons.admin_panel_settings, 'Autorizado por', administrador['nombreUsuario'] ?? 'N/A'),
                        ]),
                        const SizedBox(height: 20),
                      ],

                      if (estado == 'aceptado' && (pdfPath != null || gdriveFolderId != null)) ...[
                        _buildSectionTitle('Documentos y Reportes'),
                        const SizedBox(height: 12),
                        if (pdfPath != null && pdfPath.isNotEmpty) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[700], foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.picture_as_pdf_outlined),
                              label: const Text('Descargar Reporte PDF'),
                              onPressed: () => widget.onDescargarPdf(pdfPath),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (gdriveFolderId != null && gdriveFolderId.isNotEmpty)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[700], foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.cloud_upload_outlined),
                              label: const Text('Ver Fotos en Drive'),
                              onPressed: () => widget.onAbrirCarpeta(gdriveFolderId),
                            ),
                          ),
                        const SizedBox(height: 20),
                      ],
                      
                      if (_getBotones().isNotEmpty) ...[
                        _buildSectionTitle('Acciones'),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: _getBotones()),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _getBotones() {
    final estado = (widget.prestamo['estadoentrega'] as String).toLowerCase();
    switch (estado) {
      case 'pendiente':
        return [_buildActionButton('aceptado', Colors.green, Icons.check), _buildActionButton('rechazado', Colors.red, Icons.close)];
      case 'aceptado':
        return [_buildActionButton('devuelto', Colors.blue, Icons.assignment_return)];
      default:
        return [];
    }
  }

  Widget _buildActionButton(String accion, Color color, IconData icon) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
      onPressed: widget.loading ? null : () => widget.onCambiarEstado(widget.prestamo['idPrestamo'], accion),
      icon: Icon(icon, size: 18),
      label: Text(accion.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSectionTitle(String title) => Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)));

  Widget _buildInfoCard(List<Widget> children) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[200]!)),
        child: Column(children: children),
      );

  Widget _buildInfoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 145, 144, 144))),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w600)),
              ],
            )),
          ],
        ),
  );

  String _fmtDate(String? raw) {
    if (raw == null) return 'N/A';
    try {
      final d = DateTime.parse(raw);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return raw;
    }
  }
}
