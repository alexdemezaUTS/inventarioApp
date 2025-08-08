import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';                // ⭐
import 'package:flutter_application_4/services/prestamo_service.dart';
import '../screens/empleado_home.dart';

class MisPrestamosScreen extends StatefulWidget {
  const MisPrestamosScreen({Key? key}) : super(key: key);

  @override
  State<MisPrestamosScreen> createState() => _MisPrestamosScreenState();
}

class _MisPrestamosScreenState extends State<MisPrestamosScreen> {
  final _svc = PrestamoService();
  final _scroll = ScrollController();

  List<Map<String, dynamic>> _prestamos = [];
  bool _loading = true;
  String _error = '';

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

  /* ────────── Cargar préstamos del usuario ────────── */
  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final datos = await _svc.obtenerPrestamosUsuario();
      setState(() {
        _prestamos = List<Map<String, dynamic>>.from(datos);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar préstamos: $e';
        _loading = false;
      });
    }
  }

  /* ────────── Abrir carpeta de Drive ────────── */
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

  /* ────────── Volver a pantalla Empleado ────────── */
  void _volverEmpleado() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => EmpleadoView()),
      (_) => false,
    );
  }

  /* ────────── UI ────────── */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Préstamos'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _volverEmpleado),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _cargar)],
      ),
      body: _body(),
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
    if (_prestamos.isEmpty) {
      return const Center(child: Text('No tienes préstamos registrados'));
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      child: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(8),
          itemCount: _prestamos.length,
          itemBuilder: (_, i) => _card(_prestamos[i]),
        ),
      ),
    );
  }

  /* ────────── Tarjeta ────────── */
  Widget _card(Map<String, dynamic> p) {
    final estado = (p['estadoentrega'] as String).toLowerCase();

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ENCABEZADO
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Préstamo #${p['idPrestamo']}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
              Chip(
                label: Text(estado.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                backgroundColor: _colorEstado(estado),
              ),
            ],
          ),
          const Divider(),

          // INFO BÁSICA
          _info(Icons.store_mall_directory, 'Destino:',
              p['almacen_destino']?['nombreAlmacen']?.toString() ?? '—'),
          _info(Icons.calendar_today, 'Fecha préstamo:', _fmtDate(p['fechaPrestamo'])),
          if (p['fechaEntrega'] != null)
            _info(Icons.calendar_today_outlined, 'Fecha entrega:', _fmtDate(p['fechaEntrega'])),

          // DETALLES
          if (p['detalles']?.toString().isNotEmpty ?? false) ...[
            const Divider(), _info(Icons.description, 'Detalles:', p['detalles']),
          ],

          // ADMINISTRADOR
          if (p['administrador'] != null) ...[
            const Divider(),
            _info(Icons.person, 'Autorizado por:', p['administrador']?['nombreUsuario'] ?? 'N/A'),
          ],

          // BOTÓN SUBIR FOTOS (solo aceptado)
          if (estado == 'aceptado' && p['gdrive_folder_id'] != null) ...[
            const Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                icon: const Icon(Icons.cloud_upload_outlined, size: 18, color: Colors.white),
                label: const Text('Subir fotos', style: TextStyle(color: Colors.white)),
                onPressed: () => _abrirCarpeta(p['gdrive_folder_id']),
              ),
            ),
          ],

          // ARTÍCULOS
          if (p['detalles_prestamo'] != null && p['detalles_prestamo'].isNotEmpty) ...[
            const Divider(),
            Text('Artículos prestados:',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
            const SizedBox(height: 6),
            ...p['detalles_prestamo'].map<Widget>((d) {
              final mat = d['material'] ?? {};
              final nombre = mat['nombreMaterial'] ?? 'Material';
              final marca  = mat['marcaMaterial']  ?? 'N/D';
              final serie  = mat['numeroSerie']    ?? 'N/D';
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: Colors.blue.shade600)),
                    Expanded(child: Text('$nombre  |  Marca: $marca  |  Serie: $serie')),
                  ],
                ),
              );
            }),
          ],
        ]),
      ),
    );
  }

  /* ────────── Helpers ────────── */
  Widget _info(IconData ic, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Icon(ic, size: 18, color: Colors.blue.shade600),
          const SizedBox(width: 6),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                children: [
                  TextSpan(text: '$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ]),
      );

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
      case 'aceptado' : return Colors.green;
      case 'rechazado': return Colors.red;
      case 'devuelto' : return Colors.blue;
      default         : return Colors.grey;
    }
  }
}
