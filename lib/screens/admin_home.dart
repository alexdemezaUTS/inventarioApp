import 'package:flutter/material.dart';
import 'package:flutter_application_4/adminboss/prestamos.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_4/adminscreens/lista_material_user.dart';
 // 👈 NUEVA importación

class AdminView extends StatelessWidget {
  const AdminView({super.key});

  // ------------------------- Lista de materiales ---------------------------
  Future<void> _abrirMateriales(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final idAlmacen = prefs.getInt('idAlmacen');

    if (idAlmacen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No se encontró el ID del almacén')),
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

  // --------------------------- Construye la UI -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel Administrador')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text('Menú', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('Materiales'),
              onTap: () => _abrirMateriales(context),
            ),
            // -------------------- Nuevo ítem: Préstamos ---------------------
            ListTile(
              leading: const Icon(Icons.share_arrival_time),
              title: const Text('Préstamos'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GestionPrestamosAlmacenScreen(),
                  ),
                );
              },
            ),
            // --------------------- Cerrar sesión ---------------------------
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar Sesión'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login', // Asegúrate de que esta ruta exista
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        ),
      ),
      body: const Center(child: Text('Bienvenido Administrador')),
    );
  }
}
