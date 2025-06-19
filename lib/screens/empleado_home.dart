import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Empleado',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => EmpleadoView(),
        '/camera': (context) => CameraView(),
        '/chats': (context) => ChatsView(),
        '/status': (context) => StatusView(),
        '/calls': (context) => CallsView(),
      },
    );
  }
}

class EmpleadoView extends StatefulWidget {
  @override
  _EmpleadoViewState createState() => _EmpleadoViewState();
}

class _EmpleadoViewState extends State<EmpleadoView> {
  int _currentIndex = 1; // Empezar en Chats como WhatsApp

  // Lista de rutas correspondientes a cada pestaña
  final List<String> _routePaths = [
    '/camera',
    '/chats',
    '/status',
    '/calls',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Navigator(
        key: GlobalKey(),
        initialRoute: '/chats', // Ruta inicial
        onGenerateRoute: (settings) {
          WidgetBuilder builder;
          switch (settings.name) {
            case '/camera':
              builder = (context) => CameraView();
              break;
            case '/chats':
              builder = (context) => ChatsView();
              break;
            case '/status':
              builder = (context) => StatusView();
              break;
            case '/calls':
              builder = (context) => CallsView();
              break;
            default:
              builder = (context) => ChatsView();
          }
          return MaterialPageRoute(builder: builder, settings: settings);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          // Navegar a la ruta correspondiente
          Navigator.of(context).pushReplacementNamed(_routePaths[index]);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Cámara',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.circle_outlined),
            label: 'Estados',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.call),
            label: 'Llamadas',
          ),
        ],
      ),
    );
  }
}

// Vistas para cada pestaña
class CameraView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cámara')),
      body: Center(child: Text('Vista de Cámara')),
    );
  }
}

class ChatsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chats')),
      body: Center(child: Text('Vista de Chats')),
    );
  }
}

class StatusView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Estados')),
      body: Center(child: Text('Vista de Estados')),
    );
  }
}

class CallsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Llamadas')),
      body: Center(child: Text('Vista de Llamadas')),
    );
  }
}