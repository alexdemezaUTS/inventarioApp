import 'package:flutter/material.dart';
import 'package:flutter_application_4/screens/adminboss_home.dart';
import '../models/user_modelo.dart';
import '../services/user_service.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  final UserService _svc = UserService();
  late Future<List<Usuario>> _usuariosF;
  int _tipoSel = 2; // 2 = administrador, 1 = empleado

  @override
  void initState() {
    super.initState();
    _usuariosF = _svc.getUsuarios();
  }

  /* -------- refrescar SIN devolver Future -------- */
  void _refresh() {
    _usuariosF = _svc.getUsuarios(); // asignas el nuevo Future
    setState(() {});                 // redibujas de forma síncrona
  }

  /* -------- diálogo de edición -------- */
  void _editar(Usuario u) {
    final cNombre  = TextEditingController(text: u.nombreUsuario ?? '');
    final cPape    = TextEditingController(text: u.primerApellido ?? '');
    final cSape    = TextEditingController(text: u.segundoApellido ?? '');
    final cCorreo  = TextEditingController(text: u.correo ?? '');
    final cCelular = TextEditingController(text: u.celular ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar usuario'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _campo(cNombre , 'Nombre'),
            _campo(cPape   , 'Primer apellido'),
            _campo(cSape   , 'Empresa'),
            _campo(cCorreo , 'Correo'),
            _campo(cCelular, 'Celular'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final mod = Usuario(
                idUsuario      : u.idUsuario,
                nombreUsuario  : cNombre.text.trim(),
                primerApellido : cPape.text.trim(),
                segundoApellido: cSape.text.trim(),
                correo         : cCorreo.text.trim(),
                celular        : cCelular.text.trim(),
                tipoUsuario    : u.tipoUsuario,
                idAlmacen      : u.idAlmacen,
                nombreAlmacen  : u.nombreAlmacen,
              );
              await _svc.updateUsuario(u.idUsuario, mod);
              if (mounted) Navigator.pop(context);
              _refresh();                       // redibujas tras la actualización
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  /* -------- eliminar -------- */
  Future<void> _eliminar(int id) async {
    await _svc.deleteUsuario(id);   // operación async
    if (mounted) _refresh();        // luego refrescas
  }

  /* ---------------- UI ---------------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de usuarios'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => AdminBossView()),
          ),
        ),
        actions: [
          DropdownButton<int>(
            value: _tipoSel,
            underline: const SizedBox(),
            onChanged: (v) => setState(() => _tipoSel = v ?? 2),
            items: const [
              DropdownMenuItem(value: 2, child: Text('Administradores')),
              DropdownMenuItem(value: 1, child: Text('Empleados')),
            ],
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: FutureBuilder<List<Usuario>>(
        future: _usuariosF,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          final lista = snap.data!
              .where((u) => u.tipoUsuario == _tipoSel)
              .toList();

          if (lista.isEmpty) {
            return const Center(child: Text('Sin usuarios'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: lista.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _card(lista[i]),
          );
        },
      ),
    );
  }

  /* -------- tarjeta bonita -------- */
  Widget _card(Usuario u) {
    final nombreCompleto = '${u.nombreUsuario ?? ''} ${u.primerApellido ?? ''}';
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: Colors.blue.shade700,
            child: Text(
              (u.nombreUsuario?.isNotEmpty ?? false)
                  ? u.nombreUsuario![0].toUpperCase()
                  : '?',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombreCompleto,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                if ((u.segundoApellido ?? '').isNotEmpty)
                  Text(u.segundoApellido!,
                      style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: -4,
                  children: [
                    _chip(Icons.email, u.correo ?? ''),
                    if ((u.celular ?? '').isNotEmpty)
                      _chip(Icons.phone, u.celular!),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.orange),
            onPressed: () => _editar(u),
            tooltip: 'Editar',
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _eliminar(u.idUsuario),
            tooltip: 'Eliminar',
          ),
        ]),
      ),
    );
  }

  /* -------- helpers -------- */
  Widget _campo(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            isDense: true,
          ),
        ),
      );

  Widget _chip(IconData ic, String txt) => Chip(
        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
        avatar: Icon(ic, size: 16, color: Colors.white),
        label: Text(txt, overflow: TextOverflow.ellipsis),
        backgroundColor: Colors.blue.shade100,
      );
}
