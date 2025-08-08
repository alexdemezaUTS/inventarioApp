import 'package:flutter/material.dart';
import 'package:flutter_application_4/screens/empleado_home.dart';
import 'package:intl/intl.dart';

import '../models/almacen_modelo.dart';
import '../services/almacen_service.dart';
import '../services/prestamo_service.dart';
import 'add_detalles.dart';

class CreatePrestamoPage extends StatefulWidget {
  const CreatePrestamoPage({Key? key}) : super(key: key);

  @override
  State<CreatePrestamoPage> createState() => _CreatePrestamoPageState();
}

class _CreatePrestamoPageState extends State<CreatePrestamoPage> {
  final _formKey   = GlobalKey<FormState>();
  final _svc       = PrestamoService();
  final _almacenSv = AlmacenService();
  final _detCtrl   = TextEditingController();

  List<Almacen> _almacenes = [];
  int? _destino;
  DateTime? _fPrestamo, _fEntrega;
  bool _loadingAlm = true, _loadingGuardar = false;

  @override
  void initState() {
    super.initState();
    _almacenSv.getAlmacenes().then((list) {
      setState(() {
        _almacenes  = list;
        _loadingAlm = false;
      });
    }).catchError((e) {
      setState(() => _loadingAlm = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    });
  }

  Future<void> _pick(DateTime initial, ValueChanged<DateTime> cb) async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate : DateTime(2100),
      initialDate: initial,
    );
    if (d != null) cb(d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _fPrestamo == null) return;
    _formKey.currentState!.save();

    setState(() => _loadingGuardar = true);
    try {
      final p = await _svc.crearPrestamo(
        idAlmacenDestino: _destino!,
        idAlmacenOrigen : null,            // <-- explícitamente null
        fechaPrestamo   : _fPrestamo!,
        fechaEntrega    : _fEntrega,
        detalles        : _detCtrl.text.trim().isEmpty ? null : _detCtrl.text.trim(),
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AddDetallesPage(idPrestamo: p['idPrestamo']),
        ),
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Préstamo creado.')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loadingGuardar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo préstamo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const EmpleadoView()),
            (_) => false,
          ),
        ),
      ),
      body: _loadingAlm
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(labelText: 'Almacén destino'),
                      items: _almacenes
                          .map((a) => DropdownMenuItem(value: a.idAlmacen, child: Text(a.nombreAlmacen)))
                          .toList(),
                      onChanged: (v) => setState(() => _destino = v),
                      validator: (v) => v == null ? 'Selecciona almacén' : null,
                    ),
                    ListTile(
                      title: Text(_fPrestamo == null
                          ? 'Selecciona fecha préstamo'
                          : DateFormat.yMd().format(_fPrestamo!)),
                      trailing: const Icon(Icons.date_range),
                      onTap: () => _pick(DateTime.now(), (d) => setState(() => _fPrestamo = d)),
                    ),
                    ListTile(
                      title: Text(_fEntrega == null
                          ? 'Selecciona fecha entrega (opcional)'
                          : DateFormat.yMd().format(_fEntrega!)),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: () => _pick(
                        _fPrestamo ?? DateTime.now(),
                        (d) => setState(() => _fEntrega = d),
                      ),
                    ),
                    TextFormField(
                      controller: _detCtrl,
                      decoration: const InputDecoration(labelText: 'Detalles'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _loadingGuardar ? null : _submit,
                      child: _loadingGuardar
                          ? const CircularProgressIndicator()
                          : const Text('Crear'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
