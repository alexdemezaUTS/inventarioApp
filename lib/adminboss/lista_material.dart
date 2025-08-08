import 'package:flutter/material.dart';
import '../models/material_modelo.dart';
import '../services/material_service.dart';
import '../models/almacen_modelo.dart';
import '../services/almacen_service.dart';
import 'navbar.dart';

class ListaMateriales extends StatefulWidget {
  @override
  _ListaMaterialesState createState() => _ListaMaterialesState();
}

class _ListaMaterialesState extends State<ListaMateriales> {
  final MaterialService _service = MaterialService();
  late Future<List<MaterialItem>> _materiales;

  // NUEVO: Controlador y estado para la búsqueda
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _materiales = _service.getMateriales();
    // NUEVO: Listener para actualizar el estado de la búsqueda
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text;
      });
    });
  }

  // NUEVO: Liberar el controlador para evitar fugas de memoria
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

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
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
            '¿Estás seguro de que deseas cerrar sesión?\n\nSerás redirigido a la pantalla de inicio de sesión.',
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
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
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
      body: Stack(
        children: [
          // NUEVO: Se envuelve en un Column para añadir el buscador arriba
          Column(
            children: [
              // NUEVO: Widget de campo de texto para el buscador
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o N° de serie...',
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
              // NUEVO: Se usa Expanded para que la lista ocupe el espacio restante
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 100),
                  child: FutureBuilder<List<MaterialItem>>(
                    future: _materiales,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting)
                        return Center(child: CircularProgressIndicator());
                      if (snapshot.hasError)
                        return Center(child: Text('Error: ${snapshot.error}'));

                      final allItems = snapshot.data!;
                      
                      // NUEVO: Lógica de filtrado
                      final filteredItems = allItems.where((item) {
                        final nombreLower = item.nombreMaterial?.toLowerCase() ?? '';
                        final serieLower = item.numeroSerie?.toLowerCase() ?? '';
                        final queryLower = _query.toLowerCase();

                        return nombreLower.contains(queryLower) || serieLower.contains(queryLower);
                      }).toList();


                      if (allItems.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No hay materiales registrados',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Toca el botón "+" para agregar tu primer material',
                                style: TextStyle(color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      // NUEVO: Mensaje si no hay resultados de búsqueda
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
                        // NUEVO: Se usa la lista filtrada (filteredItems)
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
                                        IconButton(
                                          icon: Icon(Icons.edit, color: Colors.white),
                                          onPressed: () => _mostrarFormulario(material: item),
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
                                                  Text(
                                                    'Marca',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    item.marcaMaterial ?? 'Sin marca',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.black54,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Grupo',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    item.color ?? 'Sin grupo',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.black54,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        
                                        SizedBox(height: 16),
                                        
                                        Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Descripción',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              SizedBox(height: 8),
                                              Text(
                                                item.descripcionMaterial ?? 'Sin descripción',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        
                                        SizedBox(height: 16),
                                        
                                        Container(
                                          padding: EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[50],
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      'N° Serie: ${item.numeroSerie ?? '---'}',
                                                      style: TextStyle(fontSize: 12, color: Colors.black54),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      'Almacén: ${item.nombreAlmacen ?? '---'}',
                                                      style: TextStyle(fontSize: 12, color: Colors.black54),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      'Estatus: ${item.estatus ?? '---'}',
                                                      style: TextStyle(fontSize: 12, color: Colors.black54),
                                                    ),
                                                  ),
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
                                                Container(
                                                  width: 12,
                                                  height: 12,
                                                  decoration: BoxDecoration(
                                                    color: _getStatusColor(item.estado),
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  _getStatusText(item.estado),
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Spacer(),
                                            Text(
                                              item.numeroSerie ?? 'TX00000',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            IconButton(
                                              icon: Icon(Icons.delete, color: Colors.red),
                                              onPressed: () => _eliminar(item.idMaterial),
                                            ),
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
              ),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 90,
            child: FloatingActionButton(
              onPressed: () => _mostrarFormulario(),
              backgroundColor: const Color(0xFF1E88E5),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: const CustomBottomNavBar(),
          ),
        ],
      ),
    );
  }

  void _mostrarFormulario({MaterialItem? material}) async {
    final almacenService = AlmacenService();
    try {
      final almacenes = await almacenService.getAlmacenes();
      if (almacenes.isEmpty && mounted) {
        _showErrorSnackBar("No hay Sedes disponibles. Cree uno primero.");
        return;
      }
      
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _MaterialFormDialog(
          material: material,
          almacenes: almacenes,
          service: _service,
        ),
      );

      if (result == true) {
        _refresh();
      }
    } catch (e) {
      _showErrorSnackBar("Error al cargar Sedes: ${e.toString()}");
    }
  }

  void _eliminar(int id) async {
    bool? confirmar = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar Eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar este material?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _service.deleteMaterial(id);
        _refresh();
      } catch (e) {
        _showErrorSnackBar("Error al eliminar: ${e.toString()}");
      }
    }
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

// ==========================================================
// == WIDGET DE FORMULARIO DE MATERIAL (NUEVO/EDITAR) ==
// ==========================================================

class _MaterialFormDialog extends StatefulWidget {
  final MaterialItem? material;
  final List<Almacen> almacenes;
  final MaterialService service;

  const _MaterialFormDialog({
    Key? key,
    this.material,
    required this.almacenes,
    required this.service,
  }) : super(key: key);

  @override
  _MaterialFormDialogState createState() => _MaterialFormDialogState();
}

class _MaterialFormDialogState extends State<_MaterialFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores para los campos del formulario
  late TextEditingController _nombreController;
  late TextEditingController _marcaController;
  late TextEditingController _numeroSerieController;
  late TextEditingController _descripcionController;
  late TextEditingController _colorController;
  late TextEditingController _estatusDetalleController;

  // Variables de estado para los Dropdowns
  String? _estadoSeleccionado;
  int? _selectedAlmacenId;

  // **NUEVO: Estado para el dropdown de estatus**
  String? _estatusOpcionSeleccionada;

  final List<String> marcasDisponibles = [
    'Samsung', 'LG', 'Carrier', 'Trane', 'Daikin', 'Lenovo', 'Panasonic', 'Crow pi', 'Dobot', 'Pi-Top', 'Dell', 'Otra'
  ];

  final List<String> estatusOpciones = [
    'En buen estado-Completo',
    'En mal estado-Completo',
    'Incompleto'
  ];

  @override
  void initState() {
    super.initState();
    final m = widget.material;

    _nombreController = TextEditingController(text: m?.nombreMaterial ?? '');
    _marcaController = TextEditingController(text: m?.marcaMaterial ?? 'Samsung');
    _numeroSerieController = TextEditingController(text: m?.numeroSerie ?? '');
    _descripcionController = TextEditingController(text: m?.descripcionMaterial ?? '');
    _colorController = TextEditingController(text: m?.color ?? '');
    _estatusDetalleController = TextEditingController();

    _estadoSeleccionado = m?.estado ?? 'libre';
    _selectedAlmacenId = m?.idAlmacen ?? (widget.almacenes.isNotEmpty ? widget.almacenes.first.idAlmacen : null);

    // **NUEVO: Lógica para inicializar el estado del estatus**
    _parseEstatus(m?.estatus);
  }

  void _parseEstatus(String? estatus) {
    if (estatus == null || estatus.isEmpty) {
      _estatusOpcionSeleccionada = estatusOpciones.first; // Valor por defecto
      return;
    }

    if (estatus.startsWith('Incompleto: ')) {
      _estatusOpcionSeleccionada = 'Incompleto';
      _estatusDetalleController.text = estatus.substring('Incompleto: '.length);
    } else if (estatusOpciones.contains(estatus)) {
      _estatusOpcionSeleccionada = estatus;
    } else {
      _estatusOpcionSeleccionada = estatusOpciones.first; // Fallback
    }
  }
  
  @override
  void dispose() {
    _nombreController.dispose();
    _marcaController.dispose();
    _numeroSerieController.dispose();
    _descripcionController.dispose();
    _colorController.dispose();
    _estatusDetalleController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      _showErrorSnackBar('Por favor, complete todos los campos obligatorios.');
      return;
    }

    // **NUEVO: Construir el string final del estatus**
    String estatusFinal = _estatusOpcionSeleccionada ?? '';
    if (_estatusOpcionSeleccionada == 'Incompleto') {
      estatusFinal = 'Incompleto: ${_estatusDetalleController.text.trim()}';
    }

    final materialData = MaterialItem(
      idMaterial: widget.material?.idMaterial ?? 0,
      nombreMaterial: _nombreController.text,
      marcaMaterial: _marcaController.text,
      numeroSerie: _numeroSerieController.text,
      descripcionMaterial: _descripcionController.text,
      color: _colorController.text,
      estatus: estatusFinal,
      estado: _estadoSeleccionado!,
      idAlmacen: _selectedAlmacenId!,
      nombreAlmacen: widget.almacenes.firstWhere((a) => a.idAlmacen == _selectedAlmacenId).nombreAlmacen,
    );

    try {
      if (widget.material == null) {
        await widget.service.createMaterial(materialData);
      } else {
        await widget.service.updateMaterial(widget.material!.idMaterial, materialData);
      }
      if (mounted) Navigator.pop(context, true); // Devuelve true para indicar éxito
    } catch (e) {
      _showErrorSnackBar("Error al guardar: ${e.toString()}");
    }
  }


  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  widget.material == null ? 'Ingrese los datos del\nproducto' : 'Editar datos del\nproducto',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      _buildTextField(label: 'Nombre', controller: _nombreController),
                      SizedBox(height: 16),
                      _buildTextField(label: 'Número de Serie', controller: _numeroSerieController),
                      SizedBox(height: 16),
                      _buildTextField(label: 'Descripción', controller: _descripcionController, maxLines: 3),
                      SizedBox(height: 16),
                      _buildDropdownField<String>(
                        label: 'Marca',
                        value: marcasDisponibles.contains(_marcaController.text) ? _marcaController.text : marcasDisponibles.first,
                        items: marcasDisponibles,
                        onChanged: (value) => setState(() => _marcaController.text = value!),
                      ),
                      SizedBox(height: 16),
                      _buildTextField(label: 'Grupo', controller: _colorController),
                      SizedBox(height: 16),

                      // ==============================================
                      // == NUEVO CAMPO DE ESTATUS CONDICIONAL ==
                      // ==============================================
                      _buildDropdownField<String>(
                        label: 'Estatus',
                        value: _estatusOpcionSeleccionada,
                        items: estatusOpciones,
                        onChanged: (value) {
                          setState(() {
                            _estatusOpcionSeleccionada = value;
                          });
                        },
                      ),
                      if (_estatusOpcionSeleccionada == 'Incompleto') ...[
                        SizedBox(height: 16),
                        _buildTextField(
                          label: 'Detalles (Incompleto)',
                          controller: _estatusDetalleController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Este campo es obligatorio.';
                            }
                            return null;
                          },
                        ),
                      ],
                      // ==============================================

                      SizedBox(height: 16),
                      _buildDropdownField<String>(
                        label: 'Condición',
                        value: _estadoSeleccionado,
                        items: ['libre', 'ocupado'],
                        itemLabels: ['Libre', 'Ocupado'],
                        onChanged: (value) => setState(() => _estadoSeleccionado = value),
                      ),
                      SizedBox(height: 16),
                      _buildDropdownField<int>(
                        label: 'Sede de Origen',
                        value: _selectedAlmacenId,
                        items: widget.almacenes.map((a) => a.idAlmacen).toList(),
                        itemLabels: widget.almacenes.map((a) => a.nombreAlmacen).toList(),
                        onChanged: (value) => setState(() => _selectedAlmacenId = value),
                      ),
                      SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _guardar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          elevation: 0,
                        ),
                        child: Text('Aceptar', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          elevation: 0,
                        ),
                        child: Text('Cancelar', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Theme.of(context).primaryColor)),
      ),
      validator: validator ?? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'El campo "$label" es obligatorio.';
        }
        return null;
      },
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T? value,
    required List<T> items,
    List<String>? itemLabels,
    required void Function(T?)? onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
      ),
      isExpanded: true,
      items: items.asMap().entries.map((entry) {
        int index = entry.key;
        T item = entry.value;
        String displayText = (itemLabels != null && itemLabels.length > index) ? itemLabels[index] : item.toString();
        return DropdownMenuItem<T>(value: item, child: Text(displayText, overflow: TextOverflow.ellipsis));
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null) {
          return 'Debe seleccionar una opción.';
        }
        return null;
      },
    );
  }
}