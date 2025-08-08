import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey            = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  /* ---------- Campos del formulario ---------- */
  String _nombreUsuario   = '';
  String _primerApellido  = '';
  String _segundoApellido = '';
  String _correo          = '';
  String _contrasena      = '';
  String _celular         = '';
  String _tipoUsuario     = '1';   // 1 = empleado, 0 = administrador

  bool _isLoading = false;

  /* ---------- Enviar formulario ---------- */
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      final resp = await ApiService.registerUser({
        'nombreUsuario'  : _nombreUsuario,
        'primerApellido' : _primerApellido,
        'segundoApellido': _segundoApellido,
        'correo'         : _correo,
        'contrasena'     : _contrasena,
        'celular'        : _celular,
        'tipo_usuario'   : _tipoUsuario,
        'idAlmacen'      : null,          // ⇠ siempre null
      });

      if (resp['success'] == true) {
        if (mounted) Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Registro exitoso')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(resp['message'] ?? 'Error en el registro')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de conexión: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /* ---------- UI ---------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Usuario'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(children: [
            _field(label: 'Nombre de Usuario*',
                   onSaved: (v) => _nombreUsuario = v!,
                   validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
            const SizedBox(height: 15),
            _field(label: 'Apellidos*',
                   onSaved: (v) => _primerApellido = v!,
                   validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
            const SizedBox(height: 15),
            _field(label: 'Empresa',
                   onSaved: (v) => _segundoApellido = v ?? ''),
            const SizedBox(height: 15),
            _field(label: 'Correo Electrónico*',
                   keyboard: TextInputType.emailAddress,
                   validator: (v) => v!.contains('@') ? null : 'Correo inválido',
                   onSaved: (v) => _correo = v!),
            const SizedBox(height: 15),
            _field(label: 'Contraseña*',
                   controller: _passwordController,
                   obscure: true,
                   validator: (v) => v!.length < 8 ? 'Mínimo 8 caracteres' : null,
                   onSaved: (v) => _contrasena = v!),
            const SizedBox(height: 15),
            _field(label: 'Celular',
                   keyboard: TextInputType.phone,
                   onSaved: (v) => _celular = v ?? ''),
            const SizedBox(height: 15),
            _tipoUsuarioDropdown(),
            const SizedBox(height: 25),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('REGISTRARSE',
                        style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
          ]),
        ),
      ),
    );
  }

  /* ---------- Widgets auxiliares ---------- */
  Widget _field({
    required String label,
    bool obscure = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    void Function(String?)? onSaved,
    TextEditingController? controller,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      onSaved: onSaved,
    );
  }

  Widget _tipoUsuarioDropdown() {
    return DropdownButtonFormField<String>(
      value: _tipoUsuario,
      decoration: InputDecoration(
        labelText: 'Tipo de Usuario*',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: const [
        DropdownMenuItem(value: '1', child: Text('Empleado')),
        DropdownMenuItem(value: '2', child: Text('Administrador')),
      ],
      validator: (v) => v == null ? 'Seleccione un tipo' : null,
      onChanged: (v) => setState(() => _tipoUsuario = v!),
    );
  }
}
