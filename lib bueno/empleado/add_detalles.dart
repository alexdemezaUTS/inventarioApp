import 'package:flutter/material.dart';

import '../models/material_modelo.dart';
import '../services/material_service.dart';
import '../services/prestamo_service.dart';
import 'prestamo_empleado.dart';

class AddDetallesPage extends StatefulWidget {
  final int idPrestamo;
  const AddDetallesPage({Key? key, required this.idPrestamo}) : super(key: key);

  @override
  State<AddDetallesPage> createState() => _AddDetallesPageState();
}

class _AddDetallesPageState extends State<AddDetallesPage> {
  final _matSvc = MaterialService();
  final _preSvc = PrestamoService();

  List<MaterialItem> _lista = [];
  List<MaterialItem> _filtrados = [];
  final List<MaterialItem> _agregados = [];
  final Set<int> _agregadosIds = {};

  bool _loading = true;
  int? _addingId;
  int? _removingId;
  final _searchCtrl = TextEditingController();

  /* ────────────────────── INIT ────────────────────── */
  @override
  void initState() {
    super.initState();
    _matSvc.getMateriales().then((l) {
      // ► Filtra SOLO estado/estatus == "libre"
      final libres = l.where((m) {
        final est = (m.estado ??  '').toLowerCase();
        return est == 'libre';
      }).toList();

      setState(() {
        _lista     = libres;
        _filtrados = libres;
        _loading   = false;
      });
    }).catchError((e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    });
    _searchCtrl.addListener(_filtrar);
  }

  /* ─────────────────── FILTRO BÚSQUEDA ────────────────── */
  void _filtrar() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtrados = _lista.where((m) {
        final serie = m.numeroSerie ?? '';
        return m.nombreMaterial.toLowerCase().contains(q) ||
               m.marcaMaterial .toLowerCase().contains(q) ||
               serie.toLowerCase().contains(q);
      }).toList();
    });
  }

  /* ─────────────────── AGREGAR MATERIAL ───────────────── */
  Future<void> _agregar(int idMat) async {
    setState(() => _addingId = idMat);
    try {
      await _preSvc.crearDetallePrestamo(
          idPrestamo: widget.idPrestamo, idMaterial: idMat);

      final item = _lista.firstWhere((m) => m.idMaterial == idMat);
      setState(() {
        _agregados.add(item);
        _agregadosIds.add(idMat);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Material agregado')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _addingId = null);
    }
  }

  /* ─────────────────── QUITAR MATERIAL ────────────────── */
  Future<void> _quitar(int idMat) async {
    setState(() => _removingId = idMat);
    try {
      await _preSvc.eliminarDetallePrestamo(
          idPrestamo: widget.idPrestamo, idMaterial: idMat);

      setState(() {
        _agregados.removeWhere((m) => m.idMaterial == idMat);
        _agregadosIds.remove(idMat);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Material eliminado')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _removingId = null);
    }
  }

  /* ─────────────────── FINALIZAR ────────────────── */
  void _finalizar() => Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MisPrestamosScreen()),
        (_) => false,
      );

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /* ─────────────────── UI ────────────────── */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text('Materiales (Préstamo #${widget.idPrestamo})')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Buscar material…',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),

                /* -------- Sección agregados -------- */
                if (_agregados.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Agregados:',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 6),
                        ..._agregados.map(
                          (m) => ListTile(
                            dense: true,
                            leading:
                                const Icon(Icons.check, color: Colors.green),
                            title: Text(m.nombreMaterial),
                            subtitle: Text(
                                'Marca: ${m.marcaMaterial}  •  Serie: ${m.numeroSerie ?? "N/D"}'),
                            trailing: _removingId == m.idMaterial
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    tooltip: 'Quitar',
                                    onPressed: () => _quitar(m.idMaterial),
                                  ),
                          ),
                        ),
                        const Divider(),
                      ],
                    ),
                  ),

                /* -------- Lista filtrada -------- */
                Expanded(
                  child: _filtrados.isEmpty
                      ? const Center(child: Text('Sin resultados'))
                      : ListView.builder(
                          itemCount: _filtrados.length,
                          itemBuilder: (_, i) {
                            final m = _filtrados[i];
                            final ya = _agregadosIds.contains(m.idMaterial);
                            return ListTile(
                              title: Text(m.nombreMaterial),
                              subtitle: Text(
                                  'Marca: ${m.marcaMaterial}\nSerie: ${m.numeroSerie ?? "N/D"}'),
                              trailing: _addingId == m.idMaterial
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : IconButton(
                                      icon: Icon(
                                        ya
                                            ? Icons.check_circle
                                            : Icons.add_circle,
                                        color: ya ? Colors.grey : Colors.green,
                                      ),
                                      tooltip:
                                          ya ? 'Ya agregado' : 'Agregar',
                                      onPressed: ya
                                          ? null
                                          : () => _agregar(m.idMaterial),
                                    ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: _finalizar,
          icon: const Icon(Icons.check),
          label: const Text('Finalizar')),
    );
  }
}
