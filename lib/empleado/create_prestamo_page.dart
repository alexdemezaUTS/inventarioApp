import 'package:flutter_application_4/empleado/prestamo_empleado.dart';
import 'package:flutter/material.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _svc = PrestamoService();
  final _almacenSv = AlmacenService();
  final _detCtrl = TextEditingController();

  List<Almacen> _almacenes = [];
  int? _destino;
  DateTime? _fPrestamo, _fEntrega;
  bool _loadingAlm = true, _loadingGuardar = false;

  @override
  void initState() {
    super.initState();
    _refrescarAlmacenes();
  }

  Future<void> _refrescarAlmacenes({String? seleccionarNombre}) async {
    setState(() => _loadingAlm = true);
    try {
      final list = await _almacenSv.getAlmacenes();
      
      int? idParaSeleccionar;
      if (seleccionarNombre != null) {
        try {
          final almacenCreado = list.firstWhere(
            (almacen) => almacen.nombreAlmacen == seleccionarNombre,
          );
          idParaSeleccionar = almacenCreado.idAlmacen;
        } catch (e) {
          print('Almacén recién creado no encontrado por nombre: $seleccionarNombre');
        }
      }

      if(mounted){
        setState(() {
          _almacenes = list;
          if (idParaSeleccionar != null) {
            _destino = idParaSeleccionar;
          }
          _loadingAlm = false;
        });
      }
    } catch (e) {
      if(mounted){
        setState(() => _loadingAlm = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error al cargar almacenes: $e')));
      }
    }
  }

  Future<void> _pick(DateTime initial, ValueChanged<DateTime> cb) async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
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
        idAlmacenOrigen: null,
        fechaPrestamo: _fPrestamo!,
        fechaEntrega: _fEntrega,
        detalles: _detCtrl.text.trim().isEmpty ? null : _detCtrl.text.trim(),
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

  void _mostrarDialogoCrearAlmacen() {
    final formKeyDialog = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController();
    final direccionCtrl = TextEditingController();
    bool isLoadingDialog = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Agregar Sede'),
              content: Form(
                key: formKeyDialog,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la Sede',
                        hintText: 'Ej: Sucursal Terán',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El nombre es obligatorio.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: direccionCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Dirección',
                        hintText: 'Ej: 5a Norte Pte 1234, Centro',
                        border: OutlineInputBorder(),
                      ),
                       validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La dirección es obligatoria.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: isLoadingDialog ? null : () async {
                    if (formKeyDialog.currentState!.validate()) {
                      setDialogState(() => isLoadingDialog = true);
                      
                      final nombre = nombreCtrl.text.trim();
                      final direccion = direccionCtrl.text.trim();
                      final nombreCompletoAlmacen = '"$nombre" $direccion';
                      
                      try {
                        await _almacenSv.createAlmacen(nombreCompletoAlmacen);
                        
                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sede creada con éxito.'), backgroundColor: Colors.green),
                          );
                          
                          _refrescarAlmacenes(seleccionarNombre: nombreCompletoAlmacen); 
                        }
                      } catch (e) {
                         if(mounted){
                           ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                           );
                         }
                      } finally {
                         if(mounted){
                           setDialogState(() => isLoadingDialog = false);
                         }
                      }
                    }
                  },
                  child: isLoadingDialog
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 80,
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 2, 101, 194),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const MisPrestamosScreen()),
                        (_) => false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Creación de prestamo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            Expanded(
              child: Container(
                color: const Color(0xFFF5F5F5),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: _loadingAlm
                      ? const Center(child: CircularProgressIndicator())
                      : Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Seleccione la sucursal destino',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 10),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color.fromARGB(255, 94, 168, 236),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButtonFormField<int>(
                                          value: _destino,
                                          isExpanded: true,
                                          dropdownColor: const Color.fromARGB(255, 94, 168, 236),
                                          style: const TextStyle(
                                            color: Color.fromARGB(255, 0, 0, 0),
                                            fontSize: 16,
                                          ),
                                          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                                          items: _almacenes.map((Almacen almacen) {
                                            return DropdownMenuItem<int>(
                                              value: almacen.idAlmacen,
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                                child: Text(almacen.nombreAlmacen, overflow: TextOverflow.ellipsis),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (int? newValue) {
                                            setState(() => _destino = newValue);
                                          },
                                          validator: (v) => v == null ? 'Selecciona almacén' : null,
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            errorStyle: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.orangeAccent,
                                            ),
                                            contentPadding: EdgeInsets.symmetric(vertical: 5)
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Ink(
                                    decoration: const ShapeDecoration(
                                      color: Color.fromARGB(255, 2, 101, 194),
                                      shape: CircleBorder(),
                                      shadows: [BoxShadow(blurRadius: 3, color: Colors.black26, offset: Offset(0, 2))]
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.add, color: Color.fromARGB(255, 0, 0, 0)),
                                      onPressed: _mostrarDialogoCrearAlmacen,
                                      tooltip: 'Crear nuevo almacén',
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 30),
                              
                              const Text(
                                'Seleccione las fechas',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 15),
                              
                              _buildDateSelector(
                                'Fecha de préstamo*',
                                _fPrestamo,
                                (date) => setState(() => _fPrestamo = date),
                              ),
                              
                              const SizedBox(height: 15),
                              
                              _buildDateSelector(
                                'Fecha de entrega ',
                                _fEntrega,
                                (date) => setState(() => _fEntrega = date),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              TextFormField(
                                controller: _detCtrl,
                                decoration: InputDecoration(
                                  labelText: 'Detalles (opcional)',
                                  labelStyle: TextStyle(color: Colors.grey[600], fontSize: 15),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.all(15),
                                ),
                                maxLines: 3,
                              ),
                              
                              const Spacer(),
                              
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.of(context).pop(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.grey[300],
                                        foregroundColor: Colors.black87,
                                        padding: const EdgeInsets.symmetric(vertical: 15),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: const Text('Cancelar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _loadingGuardar ? null : _submit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color.fromARGB(255, 2, 101, 194),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 15),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: _loadingGuardar
                                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                                          : const Text('Continuar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(String label, DateTime? selectedDate, Function(DateTime) onDateSelected) {
    return GestureDetector(
      onTap: () => _pick(
        selectedDate ?? DateTime.now(),
        (d) => onDateSelected(d),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedDate != null
                  ? '${label.split('*').first}: ${DateFormat.yMd().format(selectedDate)}'
                  : label,
              style: TextStyle(
                fontSize: 16,
                color: selectedDate != null ? Colors.black87 : Colors.grey[700],
              ),
            ),
            Icon(Icons.calendar_month_outlined, color: Colors.grey[700]),
          ],
        ),
      ),
    );
  }
}