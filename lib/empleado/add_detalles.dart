import 'package:flutter/material.dart';

import '../models/material_modelo.dart';
import '../services/material_service.dart';
import '../services/prestamo_service.dart';
import 'prestamo_empleado.dart';

class AddDetallesPage extends StatelessWidget {
  final int idPrestamo;
  const AddDetallesPage({Key? key, required this.idPrestamo}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: _AddDetallesPageView(idPrestamo: idPrestamo),
    );
  }
}

class _AddDetallesPageView extends StatefulWidget {
  final int idPrestamo;
  const _AddDetallesPageView({Key? key, required this.idPrestamo}) : super(key: key);

  @override
  State<_AddDetallesPageView> createState() => _AddDetallesPageState();
}

class _AddDetallesPageState extends State<_AddDetallesPageView> {
  final _matSvc = MaterialService();
  final _preSvc = PrestamoService();

  List<MaterialItem> _listaCompleta = [];
  List<MaterialItem> _materialesDisponibles = [];
  final List<MaterialItem> _agregados = [];
  final Set<int> _agregadosIds = {};
  
  List<Map<String, dynamic>> _materialesOcupados = [];

  bool _loading = true;
  int? _addingId;
  int? _removingId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _loading = true);
    try {
      final responses = await Future.wait([
        _matSvc.getMateriales(),
        _preSvc.getMaterialesOcupados(),
      ]);

      final todosLosMateriales = responses[0] as List<MaterialItem>;
      final ocupadosData = responses[1] as List<dynamic>;

      // Asumiendo que quieres filtrar por 'estado' y no 'estatus' en el frontend
      final libres = todosLosMateriales.where((m) => (m.estado ?? '').toLowerCase() == 'libre').toList();
      
      setState(() {
        _listaCompleta = libres;
        _materialesDisponibles = libres.where((m) => !_agregadosIds.contains(m.idMaterial)).toList();
        _materialesOcupados = List<Map<String, dynamic>>.from(ocupadosData);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error al cargar datos: $e')));
      }
    }
  }

  List<dynamic> _getFilteredMaterials(int tabIndex) {
    final listToFilter = (tabIndex == 0) ? _materialesDisponibles : _materialesOcupados;

    if (_searchQuery.isEmpty) {
      return listToFilter;
    }

    return listToFilter.where((item) {
      if (tabIndex == 0 && item is MaterialItem) {
        final serie = item.numeroSerie ?? '';
        final estatus = item.estado ?? ''; // Busqueda por estatus
        return item.nombreMaterial.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               item.marcaMaterial.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               serie.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               estatus.toLowerCase().contains(_searchQuery.toLowerCase());
      }
      if (tabIndex == 1 && item is Map<String, dynamic>) {
        final material = item['material'] as Map<String, dynamic>;
        final usuario = item['usuario'] as String;
        final almacen = item['almacen_destino'] as String? ?? '';
        final nombreMaterial = material['nombreMaterial']?.toString().toLowerCase() ?? '';
        final marcaMaterial = material['marcaMaterial']?.toString().toLowerCase() ?? '';
        final serie = material['numeroSerie']?.toString().toLowerCase() ?? '';
        final estatus = material['estatus']?.toString().toLowerCase() ?? ''; // Busqueda por estatus
        
        return nombreMaterial.contains(_searchQuery.toLowerCase()) ||
               marcaMaterial.contains(_searchQuery.toLowerCase()) ||
               serie.contains(_searchQuery.toLowerCase()) ||
               usuario.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               almacen.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               estatus.contains(_searchQuery.toLowerCase());
      }
      return false;
    }).toList();
  }

  Future<void> _agregar(int idMat) async {
    setState(() => _addingId = idMat);
    try {
      await _preSvc.crearDetallePrestamo(
          idPrestamo: widget.idPrestamo, idMaterial: idMat);

      final item = _listaCompleta.firstWhere((m) => m.idMaterial == idMat);
      setState(() {
        _agregados.add(item);
        _agregadosIds.add(idMat);
        _materialesDisponibles.removeWhere((m) => m.idMaterial == idMat);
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

  Future<void> _quitar(int idMat) async {
    setState(() => _removingId = idMat);
    try {
      await _preSvc.eliminarDetallePrestamo(
          idPrestamo: widget.idPrestamo, idMaterial: idMat);

      final item = _agregados.firstWhere((m) => m.idMaterial == idMat);
      setState(() {
        _agregados.remove(item);
        _agregadosIds.remove(idMat);
        _materialesDisponibles.add(item);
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

  void _finalizar() => Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MisPrestamosScreen()),
        (_) => false,
      );

  @override
  Widget build(BuildContext context) {
    final tabController = DefaultTabController.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: const Color.fromARGB(255, 2, 101, 194),
              padding: const EdgeInsets.all(20),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Buscar por material, usuario o almacén...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                ),
              ),
            ),

            if (_agregados.isNotEmpty)
              _buildAgregadosSection(),

            const TabBar(
              labelColor: Color.fromARGB(255, 2, 101, 194),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color.fromARGB(255, 2, 101, 194),
              indicatorWeight: 3.0,
              tabs: [
                Tab(icon: Icon(Icons.check_circle_outline), text: 'Disponibles'),
                Tab(icon: Icon(Icons.lock_outline), text: 'Ocupados'),
              ],
            ),

            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: tabController,
                      children: [
                        _buildMaterialList(tabIndex: 0),
                        _buildMaterialList(tabIndex: 1),
                      ],
                    ),
            ),
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, -2)),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _finalizar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Finalizar (${_agregados.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMaterialList({required int tabIndex}) {
    final items = _getFilteredMaterials(tabIndex);
    final bool isOcupadoTab = tabIndex == 1;

    if (items.isEmpty) {
      return Center(child: Text(isOcupadoTab ? 'No hay materiales ocupados' : 'No hay materiales disponibles'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) {
        if (isOcupadoTab) {
          final item = items[i] as Map<String, dynamic>;
          final material = item['material'] as Map<String, dynamic>;
          final usuario = item['usuario'] as String;
          final almacen = item['almacen_destino'] as String? ?? 'No especificado';
          
          return _buildOcupadoCard(material, usuario, almacen);
        } else {
          final material = items[i] as MaterialItem;
          return _buildDisponibleCard(material);
        }
      },
    );
  }

  // MODIFICADO: Se muestra el estatus del material.
  Widget _buildDisponibleCard(MaterialItem m) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 2, 101, 194),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(m.nombreMaterial, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
                _addingId == m.idMaterial
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.white, size: 28),
                        tooltip: 'Agregar',
                        onPressed: () => _agregar(m.idMaterial),
                      ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text('${m.marcaMaterial} • Serie: ${m.numeroSerie ?? "N/D"}', style: const TextStyle(fontSize: 15)),
                 const SizedBox(height: 8),
                 // NUEVO: Fila para mostrar el estatus
                 _buildInfoRow(icon: Icons.info_outline, label: 'Estatus:', value: m.estatus ?? 'No disponible')
              ],
            ),
          ),
        ],
      ),
    );
  }

  // MODIFICADO: Se muestra el estatus del material.
  Widget _buildOcupadoCard(Map<String, dynamic> material, String usuario, String almacenDestino) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[700],
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(material['nombreMaterial'] ?? 'Sin Nombre', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${material['marcaMaterial'] ?? 'Sin Marca'} • Serie: ${material['numeroSerie'] ?? "N/D"}', style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 12),
                // NUEVO: Fila para mostrar el estatus
                _buildInfoRow(icon: Icons.info_outline, label: 'Estatus:', value: material['estatus'] ?? 'No disponible'),
                const SizedBox(height: 8),
                _buildInfoRow(icon: Icons.person_outline, label: 'En posesión de:', value: usuario),
                const SizedBox(height: 8),
                _buildInfoRow(icon: Icons.warehouse_outlined, label: 'Sede:', value: almacenDestino),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey[600], size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: '$label ',
              style: TextStyle(color: Colors.grey[600]),
              children: [
                TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // MODIFICADO: Se muestra el estatus del material agregado.
  Widget _buildAgregadosSection() {
     return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 1, 78, 155),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Materiales Agregados:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: _agregados.map((m) => Card(
                color: const Color.fromARGB(255, 2, 101, 194),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.check, color: Colors.white),
                  title: Text(m.nombreMaterial, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
                  subtitle: Text(
                    '${m.marcaMaterial} • ${m.numeroSerie ?? "N/D"} • Estatus: ${m.estatus ?? "N/A"}', 
                    style: TextStyle(color: Colors.grey[300])
                  ),
                  trailing: _removingId == m.idMaterial
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                      : IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                          tooltip: 'Quitar',
                          onPressed: () => _quitar(m.idMaterial),
                        ),
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}