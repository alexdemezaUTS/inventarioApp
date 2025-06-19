import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 👈 IMPORTANTE
import 'package:flutter_application_4/screens/admin_home.dart';
import 'package:flutter_application_4/screens/adminboss_home.dart';
import 'package:flutter_application_4/screens/empleado_home.dart';
import 'package:flutter_application_4/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final correoController = TextEditingController();
  final contrasenaController = TextEditingController();
  bool isLoading = false;
  String error = '';

void login() async {
  setState(() {
    isLoading = true;
    error = '';
  });

  final result = await AuthService.login(
    correoController.text,
    contrasenaController.text,
  );

  setState(() => isLoading = false);

  if (result['success']) {
    // ✅ Guarda el ID del almacén solo si NO es tipo 2
    if (result.containsKey('idAlmacen') && result['tipo_usuario'] != '2') {
      final prefs = await SharedPreferences.getInstance();
      prefs.setInt('idAlmacen', result['idAlmacen']);
    }

    switch (result['tipo_usuario']) {
      case '0':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminView()),
        );
        break;
      case '1':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => EmpleadoView()),
        );
        break;
      case '2':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AdminBossView()),
        );
        break;
      default:
        setState(() => error = 'Tipo de usuario desconocido');
    }
  } else {
    setState(() => error = result['message']);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Iniciar sesión')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: correoController,
              decoration: InputDecoration(labelText: 'Correo'),
            ),
            TextField(
              controller: contrasenaController,
              decoration: InputDecoration(labelText: 'Contraseña'),
              obscureText: true,
            ),
            SizedBox(height: 20),
            if (isLoading) CircularProgressIndicator(),
            if (error.isNotEmpty)
              Text(error, style: TextStyle(color: Colors.red)),
            ElevatedButton(onPressed: login, child: Text('Ingresar')),
          ],
        ),
      ),
    );
  }
}
