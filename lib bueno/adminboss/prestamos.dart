import 'package:flutter/material.dart'; 

import 'package:flutter_application_4/screens/adminboss_home.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/prestamo_service.dart';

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

  List<Map<String, dynamic>> _prestamos = [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _cargarPrestamos();
  }

  Future<void> _cargarPrestamos() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final datos = await _svc.obtenerTodosPrestamos();
      setState(() {
        _prestamos = datos;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
      });
    }
  }

  Future<void> _cambiarEstado(int id, String nuevo) async {
    setState(() => _loading = true);
    try {
      await _svc.cambiarEstado(idPrestamo: id, nuevoEstado: nuevo);
      setState(() {
        final i = _prestamos.indexWhere((p) => p['idPrestamo'] == id);
        if (i != -1) _prestamos[i]['estadoentrega'] = nuevo;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Estado cambiado a $nuevo')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todos los préstamos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) =>  AdminBossView()),
            (_) => false,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarPrestamos)
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error, style: const TextStyle(color: Colors.red)),
        ),
      );
    }

    if (_prestamos.isEmpty) {
      return const Center(child: Text('No hay préstamos registrados'));
    }

    return RefreshIndicator(
      onRefresh: _cargarPrestamos,
      child: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _prestamos.length,
          itemBuilder: (_, i) => _card(_prestamos[i]),
        ),
      ),
    );
  }

  Widget _card(Map<String, dynamic> p) {
    final estado = (p['estadoentrega'] as String).toLowerCase();

    List<Widget> _botones() {
      switch (estado) {
        case 'pendiente':
          return [_btn('aceptado', Colors.green, p), _btn('rechazado', Colors.red, p)];
        case 'aceptado':
          return [_btn('devuelto', Colors.blue, p)];
        default:
          return [];
      }
    }

    final origen = p['almacen_origen']?['nombreAlmacen'] ??
        p['almacenOrigen']?['nombreAlmacen'] ??
        '—';
    final destino = p['almacen_destino']?['nombreAlmacen'] ??
        p['almacenDestino']?['nombreAlmacen'] ??
        '—';

    final empleado = p['empleado'];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Préstamo #${p['idPrestamo']}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
              Chip(
                label: Text(estado.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                backgroundColor: _colorEstado(estado),
              ),
            ],
          ),
          const Divider(),
          _info(Icons.store, 'Origen:', origen),
          _info(Icons.store_mall_directory, 'Destino:', destino),
          _info(Icons.calendar_today, 'Fecha préstamo:', _fmtDate(p['fechaPrestamo'])),
          if (p['fechaEntrega'] != null)
            _info(Icons.calendar_today_outlined, 'Fecha entrega:', _fmtDate(p['fechaEntrega'])),
          if (p['detalles']?.toString().isNotEmpty ?? false) ...[
            const Divider(),
            _info(Icons.description, 'Detalles:', p['detalles']),
          ],
          if (empleado != null) ...[
            const Divider(),
            Row(
              children: [
                Icon(Icons.person, size: 18, color: Colors.blue.shade600),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${empleado['nombreUsuario'] ?? ''} ${empleado['primerApellido'] ?? ''}'.trim(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.business, size: 18, color: Colors.blue.shade600),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    empleado['segundoApellido'] ?? '',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _info(Icons.email, 'Correo:', empleado['correo'] ?? '—'),
            _info(Icons.phone, 'Celular:', empleado['celular'] ?? '—'),
          ],
          if (p['administrador'] != null) ...[
            const Divider(),
            _info(Icons.person, 'Autorizado por:', p['administrador']['nombreUsuario']),
          ],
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
          if (p['detalles_prestamo'] != null && p['detalles_prestamo'].isNotEmpty) ...[
            const Divider(),
            Text('Artículos prestados:',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
            const SizedBox(height: 6),
            ...p['detalles_prestamo'].map<Widget>((d) {
              final mat = d['material'] ?? {};
              final nombre = mat['nombreMaterial'] ?? mat['nombre'] ?? 'Material';
              final marca = mat['marcaMaterial'] ?? 'N/D';
              final serie = mat['numeroSerie'] ?? 'N/D';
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
          if (_botones().isNotEmpty) ...[
            const Divider(),
            Wrap(spacing: 6, runSpacing: 6, children: _botones()),
          ],
        ]),
      ),
    );
  }

  Widget _btn(String lbl, Color col, Map<String, dynamic> p) => ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: col),
        onPressed: _loading ? null : () => _cambiarEstado(p['idPrestamo'], lbl),
        child: Text(lbl.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
      );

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
      return '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return raw;
    }
  }

  Color _colorEstado(String e) {
    switch (e) {
      case 'pendiente':
        return Colors.orange;
      case 'aceptado':
        return Colors.green;
      case 'rechazado':
        return Colors.red;
      case 'devuelto':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
