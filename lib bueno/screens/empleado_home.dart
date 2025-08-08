import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_4/adminscreens/lista_material_user.dart';

class EmpleadoView extends StatelessWidget {
  const EmpleadoView({super.key});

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
        title: Text('Panel Empleado'),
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
  leading: Icon(Icons.share_arrival_time),
  title: Text('Prestamos'),
  onTap: () {
    Navigator.pop(context); // cerrar drawer
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/prestamo', // asegúrate que esta ruta está declarada en tus rutas
      (Route<dynamic> route) => false, // elimina todo el stack de navegación
    );
  },
),
         ListTile(
  leading: Icon(Icons.share_arrival_time),
  title: Text(' Mis Prestamos'),
  onTap: () {
    Navigator.pop(context); // cerrar drawer
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/misprestamo', // asegúrate que esta ruta está declarada en tus rutas
      (Route<dynamic> route) => false, // elimina todo el stack de navegación
    );
  },
),
            ListTile(
  leading: Icon(Icons.logout),
  title: Text('Cerrar Sesión'),
  onTap: () {
    Navigator.pop(context); // cerrar drawer
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login', // asegúrate que esta ruta está declarada en tus rutas
      (Route<dynamic> route) => false, // elimina todo el stack de navegación
    );
  },
),
          ],
        ),
      ),
      body: Center(child: Text('Bienvenido Empleado')),
    );
  }
}
