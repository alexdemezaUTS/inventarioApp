import 'package:flutter/material.dart';
import 'package:flutter_application_4/screens/adminboss_home.dart';
import '../models/material_modelo.dart';
import '../services/material_service.dart';
import '../models/almacen_modelo.dart';
import '../services/almacen_service.dart';

class ListaMateriales extends StatefulWidget {
  @override
  _ListaMaterialesState createState() => _ListaMaterialesState();
}

class _ListaMaterialesState extends State<ListaMateriales> {
  final MaterialService _service = MaterialService();
  late Future<List<MaterialItem>> _materiales;

  @override
  void initState() {
    super.initState();
    _materiales = _service.getMateriales();
  }

  void _refresh() {
    setState(() {
      _materiales = _service.getMateriales();
    });
  }

  void _mostrarFormulario({MaterialItem? material}) async {
    final almacenService = AlmacenService();
    final almacenes = await almacenService.getAlmacenes();

    final nombreController = TextEditingController(text: material?.nombreMaterial ?? '');
    final marcaController = TextEditingController(text: material?.marcaMaterial ?? '');
    final numeroSerieController = TextEditingController(text: material?.numeroSerie ?? '');
    final descripcionController = TextEditingController(text: material?.descripcionMaterial ?? '');
    final colorController = TextEditingController(text: material?.color ?? '');
    final estatusController = TextEditingController(text: material?.estatus ?? '');
    String estadoSeleccionado = material?.estado ?? 'libre';
    int? selectedAlmacenId = material?.idAlmacen ?? (almacenes.isNotEmpty ? almacenes[0].idAlmacen : null);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(material == null ? 'Agregar Material' : 'Editar Material'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nombreController, decoration: InputDecoration(labelText: 'Nombre')),
              TextField(controller: marcaController, decoration: InputDecoration(labelText: 'Marca/Modelo')),
              TextField(controller: numeroSerieController, decoration: InputDecoration(labelText: 'Número de Serie')),
              TextField(controller: descripcionController, decoration: InputDecoration(labelText: 'Descripción')),
              TextField(controller: colorController, decoration: InputDecoration(labelText: 'Grupo')),
              TextField(controller: estatusController, decoration: InputDecoration(labelText: 'Estatus')),
              if (material != null)
                DropdownButtonFormField<String>(
                  value: estadoSeleccionado,
                  decoration: InputDecoration(labelText: 'Estado'),
                  items: ['libre', 'ocupado'].map((estado) {
                    return DropdownMenuItem<String>(
                      value: estado,
                      child: Text(estado),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) estadoSeleccionado = value;
                  },
                ),
              DropdownButtonFormField<int>(
                value: selectedAlmacenId,
                decoration: InputDecoration(labelText: 'Almacén'),
                items: almacenes.map((almacen) {
                  return DropdownMenuItem<int>(
                    value: almacen.idAlmacen,
                    child: Text(almacen.nombreAlmacen),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedAlmacenId = value;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final nuevo = MaterialItem(
                idMaterial: material?.idMaterial ?? 0,
                nombreMaterial: nombreController.text,
                marcaMaterial: marcaController.text,
                numeroSerie: numeroSerieController.text,
                descripcionMaterial: descripcionController.text,
                color: colorController.text,
                estatus: estatusController.text,
                estado: material == null ? 'libre' : estadoSeleccionado,
                idAlmacen: selectedAlmacenId!,
                nombreAlmacen: almacenes.firstWhere(
                  (a) => a.idAlmacen == selectedAlmacenId,
                  orElse: () => Almacen(idAlmacen: 0, nombreAlmacen: ''),
                ).nombreAlmacen,
              );

              if (material == null) {
                await _service.createMaterial(nuevo);
              } else {
                await _service.updateMaterial(material.idMaterial, nuevo);
              }

              Navigator.pop(context);
              _refresh();
            },
            child: Text(material == null ? 'Guardar' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  void _eliminar(int id) async {
    await _service.deleteMaterial(id);
    _refresh();
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Materiales'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            // Navega a AdminBossScreen reemplazando la pantalla actual
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => AdminBossView()),
            );
          },
        ),
      ),
      body: FutureBuilder<List<MaterialItem>>(
        future: _materiales,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));

          final items = snapshot.data!;
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  title: Text('${item.nombreMaterial} (${item.marcaMaterial})'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('N° Serie: ${item.numeroSerie ?? '---'}'),
                      Text('Descripción: ${item.descripcionMaterial ?? '---'}'),
                      Text('Grupo: ${item.color ?? '---'}'),
                      Text('Estado: ${item.estado ?? 'libre'}'),
                      Text('Estatus: ${item.estatus ?? '---'}'),
                      Text('Almacén: ${item.nombreAlmacen ?? '---'}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () => _mostrarFormulario(material: item),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () => _eliminar(item.idMaterial),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        child: Icon(Icons.add),
      ),
    );
  }
}