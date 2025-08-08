import 'package:flutter/material.dart';
import '../models/material_modelo.dart';
import '../services/material_service.dart';

class MaterialesEmpleado extends StatefulWidget {
  @override
  _MaterialesEmpleadoState createState() => _MaterialesEmpleadoState();
}

class _MaterialesEmpleadoState extends State<MaterialesEmpleado> {
  final MaterialService _service = MaterialService();
  late Future<List<MaterialItem>> _materiales;

  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _materiales = _service.getMateriales();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {
      _materiales = _service.getMateriales();
    });
  }

  void _mostrarConfirmacionCerrarSesion() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red, size: 28),
              const SizedBox(width: 12),
              const Text('Cerrar Sesión'),
            ],
          ),
          content: const Text(
            '¿Estás seguro de que deseas cerrar sesión?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (Route<dynamic> route) => false,
                );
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
        title: const Text("Consulta de Materiales"),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: _mostrarConfirmacionCerrarSesion,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.logout,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                // MODIFICADO: Texto de ayuda actualizado
                hintText: 'Buscar por nombre, serie o estatus...',
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Color(0xFF1E88E5), width: 2),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MaterialItem>>(
              future: _materiales,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: CircularProgressIndicator());
                if (snapshot.hasError)
                  return Center(child: Text('Error: ${snapshot.error}'));

                final allItems = snapshot.data!;
                
                // MODIFICADO: Lógica de búsqueda actualizada para incluir el estatus
                final filteredItems = allItems.where((item) {
                  final nombreLower = item.nombreMaterial?.toLowerCase() ?? '';
                  final serieLower = item.numeroSerie?.toLowerCase() ?? '';
                  final estatusLower = item.estatus?.toLowerCase() ?? '';
                  final queryLower = _query.toLowerCase();

                  return nombreLower.contains(queryLower) ||
                         serieLower.contains(queryLower) ||
                         estatusLower.contains(queryLower);
                }).toList();

                if (allItems.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No hay materiales para mostrar',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                if (filteredItems.isEmpty && _query.isNotEmpty) {
                  return Center(
                    child: Text(
                      'No se encontraron resultados para "$_query"',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: filteredItems.length,
                    itemBuilder: (_, i) {
                      final item = filteredItems[i];
                      return Container(
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              decoration: BoxDecoration(
                                color: Color(0xFF007AFF),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.nombreMaterial ?? 'Sin nombre',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Marca', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                                            SizedBox(height: 4),
                                            Text(item.marcaMaterial ?? 'Sin marca', style: TextStyle(fontSize: 16, color: Colors.black54)),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Grupo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                                            SizedBox(height: 4),
                                            Text(item.color ?? 'Sin grupo', style: TextStyle(fontSize: 16, color: Colors.black54)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  SizedBox(height: 16),
                                  
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Descripción', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                                        SizedBox(height: 8),
                                        Text(item.descripcionMaterial ?? 'Sin descripción', style: TextStyle(fontSize: 14, color: Colors.black54)),
                                      ],
                                    ),
                                  ),
                                  
                                  SizedBox(height: 16),
                                  
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8)),
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text('N° Serie: ${item.numeroSerie ?? '---'}', style: TextStyle(fontSize: 12, color: Colors.black54))),
                                            Expanded(child: Text('Almacén: ${item.nombreAlmacen ?? '---'}', style: TextStyle(fontSize: 12, color: Colors.black54))),
                                          ],
                                        ),
                                        SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Expanded(child: Text('Estatus: ${item.estatus ?? '---'}', style: TextStyle(fontSize: 12, color: Colors.black54))),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  SizedBox(height: 16),
                                  
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Container(width: 12, height: 12, decoration: BoxDecoration(color: _getStatusColor(item.estado), shape: BoxShape.circle)),
                                          SizedBox(width: 8),
                                          Text(_getStatusText(item.estado), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                                        ],
                                      ),
                                      Spacer(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? estado) {
    if (estado == 'libre') return Colors.green;
    if (estado == 'ocupado') return Colors.orange;
    return Colors.grey;
  }

  String _getStatusText(String? estado) {
    if (estado == 'libre') return 'Libre';
    if (estado == 'ocupado') return 'Ocupado';
    return 'Desconocido';
  }
}