import 'package:flutter_application_4/empleado/prestamo_empleado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_application_4/screens/admin_home.dart';
import 'package:flutter_application_4/adminboss/prestamos.dart';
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
  final _storage = FlutterSecureStorage();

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
      await _storage.write(key: 'idUsuario', value: result['idUsuario'].toString());
      
      if (result.containsKey('idAlmacen') && result['tipo_usuario'] == '0') {
        await _storage.write(key: 'idAlmacen', value: result['idAlmacen'].toString());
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
            MaterialPageRoute(builder: (_) => MisPrestamosScreen()),
          );
          break;
        case '2':
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => GestionPrestamosAlmacenScreen()),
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            children: [
              // Logo section
              Expanded(
                flex: 2,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 120,
                        width: 300,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/images/logo.jpeg'),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Form section
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Email field
                    Container(
                      margin: EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: TextField(
                        controller: correoController,
                        decoration: InputDecoration(
                          hintText: 'Correo electrónico',
                          hintStyle: TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    
                    // Password field
                    Container(
                      margin: EdgeInsets.only(bottom: 40),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: TextField(
                        controller: contrasenaController,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: 'Contraseña',
                          hintStyle: TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    
                    // Error message
                    if (error.isNotEmpty)
                      Container(
                        margin: EdgeInsets.only(bottom: 20),
                        child: Text(
                          error,
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
              
              // Button section
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    // Login button
                    Container(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF007AFF), // iOS blue
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 0,
                        ),
                        child: isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                'Iniciar sesión',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    correoController.dispose();
    contrasenaController.dispose();
    super.dispose();
  }
}