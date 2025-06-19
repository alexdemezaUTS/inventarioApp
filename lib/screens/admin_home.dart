import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_4/adminscreens/lista_material_user.dart';

class AdminView extends StatelessWidget {
  const AdminView({super.key});

  Future<void> _abrirMateriales(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final idAlmacen = prefs.getInt('idAlmacen');

    if (idAlmacen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: No se encontró el ID del almacén')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MaterialesAdmin(idAlmacenUsuario: idAlmacen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panel Administrador'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'Menú',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: Icon(Icons.inventory),
              title: Text('Materiales'),
              onTap: () => _abrirMateriales(context),
            ),
            ListTile(
              leading: Icon(Icons.exit_to_app),
              title: Text('Cerrar sesión'),
              onTap: () {
                Navigator.pop(context); // cerrar Drawer
                Navigator.popUntil(context, (route) => route.isFirst); // volver a login
              },
            ),
          ],
        ),
      ),
      body: Center(child: Text('Bienvenido Administrador')),
    );
  }
}
