import 'package:flutter/material.dart';

class NavbarEmple extends StatelessWidget {
  final Function(String) onFiltroCambiado;
  final String filtroActual;

  const NavbarEmple({
    Key? key,
    required this.onFiltroCambiado,
    required this.filtroActual,
  }) : super(key: key);

  Color _colorIcono(String estado) {
    return filtroActual == estado ? const Color.fromARGB(255, 1, 12, 77) : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                height: 60,
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, 2, 101, 194),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Icono Pendientes
                    IconButton(
                      icon: Icon(Icons.pending_actions, 
                          color: _colorIcono('pendiente'), size: 33),
                      onPressed: () => onFiltroCambiado('pendiente'),
                      tooltip: 'Préstamos pendientes',
                    ),
                    
                    // Icono Aceptados
                    IconButton(
                      icon: Icon(Icons.check_circle_outline, 
                          color: _colorIcono('aceptado'), size: 33),
                      onPressed: () => onFiltroCambiado('aceptado'),
                      tooltip: 'Préstamos aceptados',
                    ),
                    
                    // Icono Rechazados
                    IconButton(
                      icon: Icon(Icons.cancel_outlined, 
                          color: _colorIcono('rechazado'), size: 33),
                      onPressed: () => onFiltroCambiado('rechazado'),
                      tooltip: 'Préstamos rechazados',
                    ),
                    
                    // Icono Devueltos
                    IconButton(
                      icon: Icon(Icons.assignment_returned_outlined, 
                          color: _colorIcono('devuelto'), size: 33),
                      onPressed: () => onFiltroCambiado('devuelto'),
                      tooltip: 'Préstamos devueltos',
                    ),
                  
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}