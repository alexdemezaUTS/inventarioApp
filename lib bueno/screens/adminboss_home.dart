import 'package:flutter/material.dart';
import 'package:flutter_application_4/adminboss/prestamos.dart';
import '../adminboss/register_screen.dart';
// Asegúrate de que este archivo no exija el parámetro "token"

class AdminBossView extends StatelessWidget {

@override
Widget build(BuildContext context) {
return Scaffold(
  appBar: AppBar(
    title: Text('Admin Boss'),
  ),
  drawer: Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: Colors.blue,
          ),
          child: Text(
            'Menú AdminBoss',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
            ),
          ),
        ),
        ListTile(
          leading: Icon(Icons.home),
          title: Text('Inicio'),
          onTap: () {
            Navigator.pop(context); // cerrar drawer
            // Puedes navegar a otra pantalla si lo necesitas aquí
          },
        ),
        ListTile(
          leading: Icon(Icons.person_add),
          title: Text('Registrar Usuario'),
          onTap: () {
            Navigator.pop(context); // cerrar drawer
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RegisterScreen(),
              ),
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
),ListTile(
  leading: Icon(Icons.select_all),
  title: Text('Almacenes'),
  onTap: () {
    Navigator.pop(context); // cerrar drawer
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/almacens', // asegúrate que esta ruta está declarada en tus rutas
      (Route<dynamic> route) => false, // elimina todo el stack de navegación
    );
  },
),
ListTile(
  leading: Icon(Icons.supervised_user_circle),
  title: Text('Usuarios'),
  onTap: () {
    Navigator.pop(context); // cerrar drawer
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/usuarios', // asegúrate que esta ruta está declarada en tus rutas
      (Route<dynamic> route) => false, // elimina todo el stack de navegación
    );
  },
),
ListTile(
  leading: Icon(Icons.supervised_user_circle),
  title: Text('Materiales'),
  onTap: () {
    Navigator.pop(context); // cerrar drawer
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/materiales', // asegúrate que esta ruta está declarada en tus rutas
      (Route<dynamic> route) => false, // elimina todo el stack de navegación
    );
  },
),
ListTile(
          leading: Icon(Icons.person_add),
          title: Text('Prestamos'),
          onTap: () {
            Navigator.pop(context); // cerrar drawer
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GestionPrestamosAlmacenScreen(),
              ),
            );
          },
        ),
      ],
    ),
  ),
  body: Center(
    child: Text(
      'Bienvenido Admin Boss',
      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    ),
  ),
);
}
}
