import 'package:flutter/material.dart';
import 'package:flutter_application_4/adminboss/prestamos.dart';
import 'package:flutter_application_4/empleado/create_prestamo_page.dart';
import 'package:flutter_application_4/empleado/prestamo_empleado.dart';
import 'package:flutter_application_4/screens/adminboss_home.dart';
import 'package:flutter_application_4/adminboss/lista_almacenes.dart';
import 'package:flutter_application_4/adminboss/lista_material.dart';

import 'package:flutter_application_4/screens/login_screen.dart';
import 'package:flutter_application_4/adminboss/register_screen.dart';
import 'package:flutter_application_4/adminboss/user_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/login', // ruta inicial
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/adminBoss': (context) => AdminBossView(),
        '/almacens': (context) => ListaAlmacenes(),
        '/usuarios': (context) => UsuariosScreen(),
        '/materiales': (context) => ListaMateriales(),
        '/prestamo': (context) => const CreatePrestamoPage(),
        '/estadoprestamo': (context) => GestionPrestamosAlmacenScreen(),
        '/misprestamo': (context) =>  MisPrestamosScreen(),

        // Agrega aquí otras rutas que uses
      },
    );
  }
}
