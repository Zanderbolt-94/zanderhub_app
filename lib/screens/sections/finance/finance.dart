import 'package:flutter/material.dart';
import 'package:zanderhub/screens/sections/finance/history/history.dart';
import 'package:zanderhub/screens/sections/finance/transaction/transaction.dart';

class FinancesScreen extends StatefulWidget {
  const FinancesScreen({super.key});

  @override
  State<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends State<FinancesScreen> {
  // 1. Estado para rastrear la pestaña activa
  int _selectedIndex = 0;

  // 2. Lista de widgets de contenido (uno por cada BottomNavigationBarItem)
  final List<Widget> _pages = const [
    TransactionPage(), // Índice 0
    HistoryPage(), // Índice 2
  ];

  // 3. Función para manejar el toque del BottomNavigationBar
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: IndexedStack(
            index:
                _selectedIndex, // Muestra el widget correspondiente al índice
            children: _pages, // La lista de todos los widgets de la subsección
          ),
        ),

        // 5. BottomNavigationBar
        BottomNavigationBar(
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.payment),
              label: 'Transactions',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'History',
            ),
          ],
          currentIndex: _selectedIndex, // 6. Usar el estado actual
          onTap: _onItemTapped, // 7. Conectar con la función de manejo
          // Opcional: Estilos para que el color del ícono cambie
          selectedItemColor: const Color.fromARGB(255, 50, 6, 209),
          unselectedItemColor: Colors.grey,
        ),
      ],
    );
  }
}
