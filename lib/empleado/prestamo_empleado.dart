import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_application_4/services/prestamo_service.dart';
import 'package:flutter_application_4/empleado/headerEmple.dart';
import 'package:flutter_application_4/empleado/navbarEmple.dart';

class MisPrestamosScreen extends StatefulWidget {
  const MisPrestamosScreen({Key? key}) : super(key: key);

  @override
  State<MisPrestamosScreen> createState() => _MisPrestamosScreenState();
}

class _MisPrestamosScreenState extends State<MisPrestamosScreen> {
  final _svc = PrestamoService();
  final _scroll = ScrollController();
  final String _baseUrl = 'https://gruposat.com.mx/inventarios';

  List<Map<String, dynamic>> _prestamos = [];
  bool _loading = true;
  String _error = '';
  String _filtroActual = 'pendiente';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final datos = await _svc.obtenerPrestamosUsuario();
      if (mounted) {
        setState(() {
          _prestamos = List<Map<String, dynamic>>.from(datos);
          _loading = false;
          _error = '';
        });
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

  Future<void> _abrirCarpeta(String id) async {
    final uri = Uri.parse('https://drive.google.com/drive/folders/$id');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir la carpeta')),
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

  void _cambiarFiltro(String nuevoFiltro) {
    setState(() {
      _filtroActual = nuevoFiltro;
    });
  }

  List<Map<String, dynamic>> _filtrarPrestamos() {
    if (_filtroActual == 'todos') return _prestamos;
    return _prestamos.where((p) {
      final estado = (p['estadoentrega'] as String).toLowerCase();
      return estado == _filtroActual;
    }).toList();
  }

  void _mostrarDetalleModal(Map<String, dynamic> prestamo) {
    showDialog(
      context: context,
      builder: (context) => _DetallePrestamoModal(
        prestamo: prestamo,
        onAbrirCarpeta: _abrirCarpeta,
        onDatosGuardados: _cargar,
        onDescargarPdf: _descargarPdf,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          HeaderEmple(onRefresh: _cargar),
          Expanded(child: _body()),
          NavbarEmple(
            onFiltroCambiado: _cambiarFiltro,
            filtroActual: _filtroActual,
          ),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error.isNotEmpty) {
      return Center(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(_error, style: const TextStyle(color: Colors.red)),
      ));
    }
    final prestamosFiltrados = _filtrarPrestamos();
    if (prestamosFiltrados.isEmpty) {
      return Center(child: Text(
        'No tienes préstamos ${_filtroActual == 'todos' ? '' : 'en estado $_filtroActual'}',
        style: const TextStyle(fontSize: 16),
      ));
    }
    return RefreshIndicator(
      onRefresh: _cargar,
      child: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(8),
          itemCount: prestamosFiltrados.length,
          itemBuilder: (_, i) => _card(prestamosFiltrados[i]),
        ),
      ),
    );
  }
Widget _card(Map<String, dynamic> p) {
    final estado = (p['estadoentrega'] as String).toLowerCase();
    final estadoColor = _colorEstado(estado);
    final materiales = p['detalles_prestamo'] ?? [];
    final materialesMostrar = materiales.take(2).toList();
    final bool tienePdf = p['pdf_path'] != null && (p['pdf_path'] as String).isNotEmpty;

    // <<< INICIO DEL CAMBIO 1: Lógica para verificar materiales ocupados >>>
    // Esta variable será `true` si el préstamo está 'pendiente' y al menos uno
    // de sus materiales tiene el estado 'ocupado'.
    // NOTA: Se asume que el estado del material está en la llave 'estado'.
    // Si tu API usa otra llave (ej. 'estadoMaterial'), ajústala aquí.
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
          onTap: () => _mostrarDetalleModal(p),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E88E5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('PRÉSTAMO #${p['idPrestamo']}',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      if (estado == 'aceptado' && tienePdf)
                        const Icon(Icons.picture_as_pdf, color: Colors.white70, size: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(estado.toUpperCase(),
                            style: TextStyle(color: estadoColor, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E88E5),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.store_mall_directory, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Destino: ${p['almacen_destino']?['nombreAlmacen']?.toString() ?? '—'}',
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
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
                            child: _infoColumn(Icons.calendar_today, 'Préstamo:', _fmtDate(p['fechaPrestamo'])),
                          ),
                          Expanded(
                            child: _infoColumn(Icons.calendar_today_outlined, 'Devolución:', p['fechaEntrega'] != null ? _fmtDate(p['fechaEntrega']) : 'Pendiente'),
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
 /* Widget _card(Map<String, dynamic> p) {
    final estado = (p['estadoentrega'] as String).toLowerCase();
    final estadoColor = _colorEstado(estado);
    final materiales = p['detalles_prestamo'] ?? [];
    final materialesMostrar = materiales.take(2).toList();
    final bool tienePdf = p['pdf_path'] != null && (p['pdf_path'] as String).isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _mostrarDetalleModal(p),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E88E5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('PRÉSTAMO #${p['idPrestamo']}',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      if (estado == 'aceptado' && tienePdf)
                        const Icon(Icons.picture_as_pdf, color: Colors.white70, size: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(estado.toUpperCase(),
                            style: TextStyle(color: estadoColor, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E88E5),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.store_mall_directory, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Destino: ${p['almacen_destino']?['nombreAlmacen']?.toString() ?? '—'}',
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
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
                            child: _infoColumn(Icons.calendar_today, 'Préstamo:', _fmtDate(p['fechaPrestamo'])),
                          ),
                          Expanded(
                            child: _infoColumn(Icons.calendar_today_outlined, 'Devolución:', p['fechaEntrega'] != null ? _fmtDate(p['fechaEntrega']) : 'Pendiente'),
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
  }*/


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

  String _fmtDate(String raw) {
    try {
      final d = DateTime.parse(raw);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return raw;
    }
  }

  Color _colorEstado(String e) {
    switch (e.toLowerCase()) {
      case 'pendiente': return Colors.orange;
      case 'aceptado': return Colors.green;
      case 'rechazado': return Colors.red;
      case 'devuelto': return Colors.blue;
      default: return Colors.grey;
    }
  }
}

// =========================================================================
// == INICIO DEL WIDGET MODAL CORREGIDO ==
// =========================================================================

class _DetallePrestamoModal extends StatefulWidget {
  final Map<String, dynamic> prestamo;
  final Function(String) onAbrirCarpeta;
  final Future<void> Function() onDatosGuardados;
  final Future<void> Function(String) onDescargarPdf;

  const _DetallePrestamoModal({
    required this.prestamo,
    required this.onAbrirCarpeta,
    required this.onDatosGuardados,
    required this.onDescargarPdf,
  });

  @override
  State<_DetallePrestamoModal> createState() => _DetallePrestamoModalState();
}

class _DetallePrestamoModalState extends State<_DetallePrestamoModal> {
  // <-- CAMBIO 1: Usar dos GlobalKeys, uno para cada formulario.
  final _formKeyGuia = GlobalKey<FormState>();
  final _formKeyComentario = GlobalKey<FormState>();

  late final TextEditingController _comentarioController;
  late final TextEditingController _guiaDevolucionController;
  bool _isLoadingComentario = false;
  bool _isLoadingGuia = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _comentarioController = TextEditingController(
      text: widget.prestamo['comentarios'] ?? '',
    );
    _guiaDevolucionController = TextEditingController(
      text: widget.prestamo['guiaDevolucion'] ?? '',
    );
  }

  @override
  void dispose() {
    _comentarioController.dispose();
    _guiaDevolucionController.dispose();
    super.dispose();
  }

  Future<void> _guardarComentario() async {
    // <-- CAMBIO 2: Validar solo el formulario de comentario.
    if (!_formKeyComentario.currentState!.validate()) return;
    
    setState(() { _isLoadingComentario = true; _error = ''; });

    try {
      await PrestamoService().actualizarComentario(
        idPrestamo: widget.prestamo['idPrestamo'],
        comentario: _comentarioController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comentario guardado con éxito.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
        await widget.onDatosGuardados();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Error al guardar: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingComentario = false);
      }
    }
  }

  Future<void> _guardarGuiaDevolucion() async {
    // <-- CAMBIO 3: Validar solo el formulario de la guía.
    if (!_formKeyGuia.currentState!.validate()) return;

    setState(() => _isLoadingGuia = true);
    try {
      await PrestamoService().actualizarGuiaDevolucion(
        idPrestamo: widget.prestamo['idPrestamo'],
        guiaDevolucion: _guiaDevolucionController.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Guía de devolución guardada.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
        await widget.onDatosGuardados();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingGuia = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = (widget.prestamo['estadoentrega'] as String).toLowerCase();
    final administrador = widget.prestamo['administrador'];
    final gdriveFolderId = widget.prestamo['gdrive_folder_id'] as String?;
    final pdfPath = widget.prestamo['pdf_path'] as String?;
    final guiaEnvio = widget.prestamo['guiaEnvio'] as String?;
    final bool puedeEditarGuiaDevolucion = (guiaEnvio != null && guiaEnvio.isNotEmpty);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(16),
      // <-- CAMBIO 4: Se elimina el `Form` principal que envolvía todo.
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
                    child: Text('PRÉSTAMO #${widget.prestamo['idPrestamo']}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Detalles del Préstamo'),
                    const SizedBox(height: 12),
                    _buildInfoCard([
                      _buildInfoRow(Icons.warehouse, 'Almacén Destino', widget.prestamo['almacen_destino']?['nombreAlmacen'] ?? 'N/A'),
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
                    
                    if (estado == 'aceptado') ...[
                      _buildSectionTitle('Guías de Envío y Devolución'),
                      const SizedBox(height: 12),
                      // <-- CAMBIO 5: Se crea un Form solo para la guía de devolución.
                      Form(
                        key: _formKeyGuia,
                        child: _buildInfoCard([
                          _buildInfoRow(
                            Icons.local_shipping, 
                            'Guía de Envío', 
                            guiaEnvio ?? 'Pendiente de registro por el administrador'
                          ),
                          const Divider(height: 32),
                          TextFormField(
                            controller: _guiaDevolucionController,
                            enabled: puedeEditarGuiaDevolucion,
                            decoration: InputDecoration(
                              labelText: 'Guía de Devolución',
                              hintText: puedeEditarGuiaDevolucion 
                                ? 'Ingrese el número de guía' 
                                : 'Se habilitará al registrarse la guía de envío',
                              prefixIcon: const Icon(Icons.assignment_return),
                              border: const OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (puedeEditarGuiaDevolucion && (value == null || value.trim().isEmpty)) {
                                return 'La guía de devolución es obligatoria.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          if (_isLoadingGuia)
                            const Center(child: CircularProgressIndicator())
                          else
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.save),
                                label: const Text('Guardar Guía de Devolución'),
                                onPressed: puedeEditarGuiaDevolucion ? _guardarGuiaDevolucion : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green, foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                        ]),
                      ),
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
                    
                    if (estado == 'aceptado') ...[
                      _buildSectionTitle('Documentos y Comentarios'),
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
                            label: const Text('Subir Fotos a Drive'),
                            onPressed: () => widget.onAbrirCarpeta(gdriveFolderId),
                          ),
                        ),
                      const SizedBox(height: 20),
                      
                      // <-- CAMBIO 6: Se crea un Form solo para el comentario.
                      Form(
                        key: _formKeyComentario,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _comentarioController,
                              decoration: const InputDecoration(
                                hintText: 'Describe cualquier detalle sobre la entrega...',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.comment_outlined),
                              ),
                              maxLines: 4,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Por favor, ingrese un comentario.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            if (_isLoadingComentario)
                              const Center(child: CircularProgressIndicator())
                            else
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.save),
                                  label: const Text('Guardar Comentario'),
                                  onPressed: _guardarComentario,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green, foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (_error.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Center(child: Text(_error, style: const TextStyle(color: Colors.red))),
                        ),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)));
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 145, 144, 144))),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmtDate(String raw) {
    try {
      final d = DateTime.parse(raw);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return raw;
    }
  }
}