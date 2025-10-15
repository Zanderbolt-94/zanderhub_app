import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/providers/shopping_repository_provider.dart';
import 'package:zanderhub/models/shoppingItem/shopping_item.dart';
import 'shopping_item_form.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  void _openAddItemForm(BuildContext context, ShoppingItem? itemToEdit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // Usamos el itemToEdit opcional para el formulario
      builder: (ctx) => ShoppingItemForm(), // 💡 Corregido: Pasar itemToEdit
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shoppingItemsAsync = ref.watch(shoppingListStreamProvider);
    // 💡 Color principal que usaremos para detalles, ahora blanco para contraste
    final Color primaryColor = Colors.black;
    final Color darkColor = Colors.white; // Color de fondo principal

    return Scaffold(
      // 🔴 CAMBIO CLAVE 1: Fondo del Scaffold (Toda la pantalla)
      backgroundColor: darkColor,

      body: shoppingItemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'No hay artículos en tu lista de compras todavía. ¡Agrega uno con el botón "+".',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (ctx, index) {
                    final item = items[index];
                    return _buildShoppingListTile(
                      context,
                      ref,
                      item,
                      primaryColor,
                    );
                  },
                ),
              ),
            ],
          );
        },
        // Cambiar el color del indicador de carga
        loading: () =>
            Center(child: CircularProgressIndicator(color: primaryColor)),
        // Cambiar el color del texto de error
        error: (err, stack) => Center(
          child: Text(
            'Error al cargar la lista: $err',
            style: TextStyle(color: primaryColor),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddItemForm(context, null),
        // 💡 Ajustar colores del FAB para que contrasten
        backgroundColor: Colors.blue.shade700,
        foregroundColor: darkColor,
        child: const Icon(Icons.add),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,

      // 🔴 CAMBIO CLAVE 2: Fondo del BottomAppBar
      bottomNavigationBar: BottomAppBar(
        height: 60,
        color: darkColor, // Fondo negro
        surfaceTintColor: Colors.transparent,
        shape: const CircularNotchedRectangle(),
        child: const SizedBox.shrink(),
      ),
    );
  }

  // ----------------------------------------------------
  // NUEVA FUNCIÓN: Encabezado separado (sin ser parte del AppBar)
  // ----------------------------------------------------
  Widget _buildHeader() {
    return Container(
      // 🔴 CAMBIO CLAVE 3: Fondo del Encabezado (Container)
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
      child: Row(
        // Row ya no puede ser const porque el Text(color) es dinámico
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 💡 Emoji: Color de texto no aplica directamente, pero su contenedor sí
          const Text('📋', style: TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Text(
            'Shopping List',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black, // Texto blanco para contraste
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // Helper Widget para cada ListTile
  // ----------------------------------------------------
  Widget _buildShoppingListTile(
    BuildContext context,
    WidgetRef ref,
    ShoppingItem item,
    Color primaryColor,
  ) {
    final repo = ref.read(shoppingRepositoryProvider);
    final isChecked = item.isPurchased;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.startToEnd,
      onDismissed: (direction) {
        repo.deleteShoppingItem(item.id);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${item.name} eliminado.')));
      },
      // El color de fondo del Dismissible (al deslizar) se mantiene rojo
      background: Container(
        color: Colors.red.shade600,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.delete, color: Colors.black),
      ),

      // 🔴 CAMBIO CLAVE 4: Fondo del ListTile (Ítem de la lista)
      child: Container(
        color: Colors.white, // Fondo negro para la lista
        child: ListTile(
          leading: Checkbox(
            value: isChecked,
            // Checkbox activo en blanco para contraste
            activeColor: primaryColor,
            onChanged: (bool? newValue) {
              final updatedItem = item.copyWith(isPurchased: newValue);
              repo.saveShoppingItem(updatedItem);
            },
          ),

          title: Text(
            item.name,
            style: TextStyle(
              decoration: isChecked
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              // Texto principal en blanco o gris oscuro
              color: isChecked ? Colors.grey.shade600 : Colors.black,
            ),
          ),

          trailing: Text(
            item.quantity.toInt().toString(),
            style: TextStyle(
              decoration: isChecked
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              // Cantidad en un color de acento blanco/gris claro
              color: isChecked ? Colors.grey.shade600 : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
