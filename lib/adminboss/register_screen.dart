import 'package:flutter/material.dart';
import 'package:flutter_application_4/models/almacen_modelo.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();

  // Datos del formulario
  String _nombreUsuario = '';
  String _primerApellido = '';
  String _segundoApellido = '';
  String _correo = '';
  String _contrasena = '';
  String _celular = '';
  String _tipoUsuario = '1'; // '1' para usuario normal, '2' para administrador
  int? _selectedAlmacenId;
  String? _selectedAlmacenName;

  List<Almacen> _almacenes = [];
  bool _isLoading = false;
  bool _isLoadingAlmacenes = true;

  @override
  void initState() {
    super.initState();
    _loadAlmacenes();
  }

  Future<void> _loadAlmacenes() async {
    try {
      final response = await ApiService.getAlmacenes();
      setState(() {
        _almacenes = response;
        _isLoadingAlmacenes = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar almacenes: $e')),
      );
      setState(() => _isLoadingAlmacenes = false);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Validación adicional para administradores
    if (_tipoUsuario == '0' && _selectedAlmacenId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Los administradores deben seleccionar un almacén')),
      );
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      final response = await ApiService.registerUser({
        'nombreUsuario': _nombreUsuario,
        'primerApellido': _primerApellido,
        'segundoApellido': _segundoApellido,
        'correo': _correo,
        'contrasena': _contrasena,
        'celular': _celular,
        'tipo_usuario': _tipoUsuario,
        'idAlmacen': _tipoUsuario == '0' ? _selectedAlmacenId : null,
      });

      if (response['success'] == true) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registro exitoso!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Error en el registro')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de conexión: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registro de Usuario'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                label: 'Nombre de Usuario*',
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                onSaved: (value) => _nombreUsuario = value!,
              ),
              SizedBox(height: 15),
              _buildTextField(
                label: 'Primer Apellido*',
                validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                onSaved: (value) => _primerApellido = value!,
              ),
              SizedBox(height: 15),
              _buildTextField(
                label: 'Segundo Apellido',
                onSaved: (value) => _segundoApellido = value ?? '',
              ),
              SizedBox(height: 15),
              _buildTextField(
                label: 'Correo Electrónico*',
                keyboardType: TextInputType.emailAddress,
                validator: (value) => 
                  !value!.contains('@') ? 'Correo inválido' : null,
                onSaved: (value) => _correo = value!,
              ),
              SizedBox(height: 15),
              _buildTextField(
                label: 'Contraseña*',
                obscureText: true,
                controller: _passwordController,
                validator: (value) => 
                  value!.length < 8 ? 'Mínimo 8 caracteres' : null,
                onSaved: (value) => _contrasena = value!,
              ),
              SizedBox(height: 15),
              _buildTextField(
                label: 'Celular',
                keyboardType: TextInputType.phone,
                onSaved: (value) => _celular = value ?? '',
              ),
              SizedBox(height: 15),
              _buildTipoUsuarioDropdown(),
              SizedBox(height: 15),
              if (_tipoUsuario == '0') _buildAlmacenDropdown(),
              SizedBox(height: 25),
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'REGISTRARSE',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String?)? onSaved,
    TextEditingController? controller,
  }) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onSaved: onSaved,
      controller: controller,
    );
  }

  Widget _buildTipoUsuarioDropdown() {
    return DropdownButtonFormField<String>(
      value: _tipoUsuario,
      decoration: InputDecoration(
        labelText: 'Tipo de Usuario*',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: [
        DropdownMenuItem(
          value: '1',
          child: Text('Empleado'),
        ),
        DropdownMenuItem(
          value: '0',
          child: Text('Administrador'),
        ),
      ],
      validator: (value) => value == null ? 'Seleccione un tipo de usuario' : null,
      onChanged: (value) {
        setState(() {
          _tipoUsuario = value!;
          if (_tipoUsuario != '0') {
            _selectedAlmacenId = null;
          }
        });
      },
    );
  }

  Widget _buildAlmacenDropdown() {
    if (_isLoadingAlmacenes) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey),
        ),
        child: Row(
          children: [
            CircularProgressIndicator(strokeWidth: 2),
            SizedBox(width: 15),
            Text('Cargando almacenes...'),
          ],
        ),
      );
    }

    if (_almacenes.isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey),
        ),
        child: Column(
          children: [
            Text(
              'No hay almacenes disponibles',
              style: TextStyle(color: Colors.red),
            ),
            TextButton(
              onPressed: _loadAlmacenes,
              child: Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return DropdownButtonFormField<int>(
      value: _selectedAlmacenId,
      decoration: InputDecoration(
        labelText: 'Almacén*',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 15),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: _almacenes.map((almacen) {
        return DropdownMenuItem<int>(
          value: almacen.idAlmacen,
          child: Text(
            almacen.nombreAlmacen,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      validator: _tipoUsuario == '0' 
          ? (value) => value == null ? 'Seleccione un almacén' : null
          : null,
      onChanged: (value) {
        setState(() {
          _selectedAlmacenId = value;
          _selectedAlmacenName = _almacenes
              .firstWhere((a) => a.idAlmacen == value)
              .nombreAlmacen;
        });
      },
      isExpanded: true,
    );
  }
}