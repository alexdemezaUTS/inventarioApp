import 'package:flutter/material.dart';
import 'package:flutter_application_4/screens/adminboss_home.dart';
import '../models/user_modelo.dart';
import '../services/user_service.dart';


class UsuariosScreen extends StatefulWidget {
  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  final UserService _service = UserService();
  late Future<List<Usuario>> _usuariosFuture;
  int _tipoSeleccionado = 0; // 0: Admin, 1: Empleado

  @override
  void initState() {
    super.initState();
    _usuariosFuture = _service.getUsuarios();
  }

  void _refresh() {
    setState(() {
      _usuariosFuture = _service.getUsuarios();
    });
  }

  void _mostrarFormularioEditar(Usuario user) {
    final TextEditingController nombreController =
        TextEditingController(text: user.nombreUsuario);
    final TextEditingController correoController =
        TextEditingController(text: user.correo);
        final TextEditingController celularController =
        TextEditingController(text: user.celular);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Editar Usuario'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nombreController,
                decoration: InputDecoration(labelText: 'Nombre')),
            TextField(
                controller: correoController,
                decoration: InputDecoration(labelText: 'Correo')),
            TextField(
                controller: celularController,
                decoration: InputDecoration(labelText: 'Celular')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final actualizado = Usuario(
                idUsuario: user.idUsuario,
                nombreUsuario: nombreController.text,
                primerApellido: user.primerApellido,
                segundoApellido: user.segundoApellido,
                correo: correoController.text,
                celular: celularController.text,
                tipoUsuario: user.tipoUsuario,
                idAlmacen: user.idAlmacen,
                nombreAlmacen: user.nombreAlmacen,
              );
              await _service.updateUsuario(user.idUsuario, actualizado);
              Navigator.pop(context);
              _refresh();
            },
            child: Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _eliminarUsuario(int id) async {
    await _service.deleteUsuario(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Usuarios'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => AdminBossView()),
            );
          },
        ),
        actions: [
          DropdownButton<int>(
            value: _tipoSeleccionado,
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _tipoSeleccionado = value;
                });
              }
            },
            items: [
              DropdownMenuItem(value: 0, child: Text('Administradores')),
              DropdownMenuItem(value: 1, child: Text('Empleados')),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<Usuario>>(
        future: _usuariosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));

          final usuarios = snapshot.data!
              .where((u) => u.tipoUsuario == _tipoSeleccionado)
              .toList();

          return ListView.builder(
            itemCount: usuarios.length,
            itemBuilder: (context, index) {
              final user = usuarios[index];

              final almacenTexto = (user.idAlmacen != null && user.nombreAlmacen != null)
                  ? 'Encargado de ${user.nombreAlmacen}'
                  : '';

              return ListTile(
                title: Text('${user.nombreUsuario} (${user.correo}) (${user.celular})') ,
                subtitle: Text(almacenTexto),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () => _mostrarFormularioEditar(user),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => _eliminarUsuario(user.idUsuario),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
