import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:zanderhub/screens/sections/finance/finance.dart';
import 'package:zanderhub/screens/sections/shopping/shopping.dart';
import 'package:zanderhub/screens/sections/to_do/to_do.dart';

// Definición de las constantes de navegación (NOMBRES DE LAS RUTAS)
enum AppSection { finances, shopping, toDo }

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  // Función auxiliar que recibe el texto y lo capitaliza
  String _capitalize(String text) {
    if (text.isEmpty) return text;
    // Convierte el texto a minúsculas, luego capitaliza la primera letra.
    text = text.toLowerCase().replaceAll('_', ' ');
    return text[0].toUpperCase() + text.substring(1);
  }

  // Estado que rastrea la sección activa (por defecto, Sección 1)
  AppSection _currentSection = AppSection.finances;

  // Lista de widgets para las secciones principales (el contenido del body)
  final List<Widget> _pages = [
    const FinancesScreen(),
    const ShoppingScreen(),
    const ToDoScreen(),
  ];

  // Función para cambiar la sección actual
  void _changeSection(AppSection newSection) {
    setState(() {
      _currentSection = newSection;
    });
    // Cerrar el Drawer después de seleccionar una opción
    Navigator.of(context).pop();
  }

  // Mapear el enum a un índice entero para IndexedStack
  int _getPageIndex() {
    return _pages.indexWhere((page) {
      if (page is FinancesScreen && _currentSection == AppSection.finances) {
        return true;
      }
      if (page is ShoppingScreen && _currentSection == AppSection.shopping) {
        return true;
      }
      if (page is ToDoScreen && _currentSection == AppSection.toDo) {
        return true;
      }
      return false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _capitalize(_currentSection.toString().split('.').last.toString()),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),

      // 1. MENÚ LATERAL IZQUIERDO (DRAWER)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Cabecera del Drawer (puede ser info del usuario)
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.5),
              ),
              child: Text(
                'Navegación Principal',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),

            // Expenditures
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Finances 💳'),
              selected: _currentSection == AppSection.finances,
              onTap: () => _changeSection(AppSection.finances),
            ),

            // Shopping List
            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text('Shopping List 🛒'),
              selected: _currentSection == AppSection.shopping,
              onTap: () => _changeSection(AppSection.shopping),
            ),

            // Opción para Sección #3
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('To do ✅✅'),
              selected: _currentSection == AppSection.toDo,
              onTap: () => _changeSection(AppSection.toDo),
            ),
            const Divider(),
            // Botón de Cerrar Sesión (típico en el Drawer)
            ListTile(
              leading: Icon(
                Icons.logout,
                color: Theme.of(context).primaryColor,
              ),
              title: Text('Cerrar Sesión'),
              onTap: () {
                FirebaseAuth.instance.signOut();
                Navigator.of(context).pop(); // Cierra el Drawer
                // print('Cerrando Sesión...');
              },
            ),
          ],
        ),
      ),

      // 2. CONTENIDO PRINCIPAL (BODY)
      // IndexedStack mantiene el estado de las páginas anteriores (no las recrea)
      body: IndexedStack(index: _getPageIndex(), children: _pages),
    );
  }
}
