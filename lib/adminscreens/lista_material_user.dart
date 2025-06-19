import 'package:flutter/material.dart';
import '../models/material_modelo.dart';
import '../services/materiales_usuario_service.dart';

class MaterialesAdmin extends StatefulWidget {
  final int idAlmacenUsuario;

  const MaterialesAdmin({Key? key, required this.idAlmacenUsuario}) : super(key: key);

  @override
  _MaterialesAdminState createState() => _MaterialesAdminState();
}

class _MaterialesAdminState extends State<MaterialesAdmin> {
  final MaterialService _service = MaterialService();
  late Future<List<MaterialItem>> _materiales;

  @override
  void initState() {
    super.initState();
    _materiales = _service.getMaterialesPorAlmacen(widget.idAlmacenUsuario);
  }

  void _refresh() {
    setState(() {
      _materiales = _service.getMaterialesPorAlmacen(widget.idAlmacenUsuario);
    });
  }

  void _mostrarFormulario({MaterialItem? material}) {
    final nombreController = TextEditingController(text: material?.nombreMaterial ?? '');
    final marcaController = TextEditingController(text: material?.marcaMaterial ?? '');
    final numeroSerieController = TextEditingController(text: material?.numeroSerie ?? '');
    final descripcionController = TextEditingController(text: material?.descripcionMaterial ?? '');
    final colorController = TextEditingController(text: material?.color ?? '');
    final estatusController = TextEditingController(text: material?.estatus ?? '');
    String estadoSeleccionado = material?.estado ?? 'libre';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(material == null ? 'Agregar Material' : 'Editar Material'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nombreController, decoration: InputDecoration(labelText: 'Nombre')),
              TextField(controller: marcaController, decoration: InputDecoration(labelText: 'Marca')),
              TextField(controller: numeroSerieController, decoration: InputDecoration(labelText: 'Número de Serie')),
              TextField(controller: descripcionController, decoration: InputDecoration(labelText: 'Descripción')),
              TextField(controller: colorController, decoration: InputDecoration(labelText: 'Grupo')),
              TextField(controller: estatusController, decoration: InputDecoration(labelText: 'Estatus')),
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
                idAlmacen: widget.idAlmacenUsuario,
                nombreAlmacen: null,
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
      appBar: AppBar(title: Text('Materiales')),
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
                      Text('Estatus: ${item.estatus ?? '---'}'),
                      Text('Estado: ${item.estado ?? 'libre'}'),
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
