import 'package:flutter/material.dart';
import 'package:flutter_application_4/screens/adminboss_home.dart';
import '../models/almacen_modelo.dart';
import '../services/almacen_service.dart';
// Asegúrate que la ruta sea correcta

class ListaAlmacenes extends StatefulWidget {
  @override
  _ListaAlmacenesState createState() => _ListaAlmacenesState();
}

class _ListaAlmacenesState extends State<ListaAlmacenes> {
  final AlmacenService _service = AlmacenService();
  late Future<List<Almacen>> _almacenes;

  @override
  void initState() {
    super.initState();
    _almacenes = _service.getAlmacenes();
  }

  void _refresh() {
    setState(() {
      _almacenes = _service.getAlmacenes();
    });
  }

  void _mostrarFormulario({Almacen? almacen}) {
    final controller = TextEditingController(text: almacen?.nombreAlmacen ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(almacen == null ? 'Agregar Almacén' : 'Editar Almacén'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: 'Nombre del Almacén'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              if (almacen == null) {
                await _service.createAlmacen(controller.text);
              } else {
                await _service.updateAlmacen(almacen.idAlmacen, controller.text);
              }
              Navigator.pop(context);
              _refresh();
            },
            child: Text(almacen == null ? 'Guardar' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  void _eliminar(int id) async {
    await _service.deleteAlmacen(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Almacenes'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => AdminBossView()),
            );
          },
        ),
      ),
      body: FutureBuilder<List<Almacen>>(
        future: _almacenes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));

          final items = snapshot.data!;
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) => ListTile(
              title: Text(items[i].nombreAlmacen),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit),
                    onPressed: () => _mostrarFormulario(almacen: items[i]),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () => _eliminar(items[i].idAlmacen),
                  ),
                ],
              ),
            ),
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
