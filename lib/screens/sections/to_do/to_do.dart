import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/providers/todo_repository_provider.dart';
import 'package:zanderhub/models/toDo/todo_item.dart';
import 'package:zanderhub/screens/sections/to_do/to_do_form.dart';

class ToDoScreen extends ConsumerWidget {
  const ToDoScreen({super.key});

  void _openAddEditForm(BuildContext context, ToDoItem? itemToEdit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // Se corrigió aquí para asegurar que se pase el ítem a editar
      builder: (ctx) => ToDoForm(itemToEdit: itemToEdit),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todoItemsAsync = ref.watch(todoListStreamProvider);
    final todoRepo = ref.read(todoRepositoryProvider);
    final Color primaryColor = Colors.white; // Color de acento para fondo negro
    final Color darkColor = Colors.black; // Color de fondo principal

    return Scaffold(
      backgroundColor: primaryColor,

      body: todoItemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Column(
              children: [
                _buildHeader(), // Mostrar el título
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'No hay tareas pendientes. Crea una con el botón "+".',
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
              _buildHeader(), // Mostrar el título
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (ctx, index) {
                    final item = items[index];
                    return _buildToDoListTile(
                      context,
                      item,
                      todoRepo,
                      primaryColor,
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () =>
            Center(child: CircularProgressIndicator(color: primaryColor)),
        error: (err, stack) => Center(
          child: Text(
            'Error al cargar tareas: $err',
            style: TextStyle(color: primaryColor),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddEditForm(context, null),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: primaryColor,
        child: const Icon(Icons.add),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,

      bottomNavigationBar: BottomAppBar(
        height: 60,
        color: primaryColor, // Fondo negro para la barra inferior
        surfaceTintColor: Colors.transparent,
        shape: const CircularNotchedRectangle(),
        child: const SizedBox.shrink(),
      ),
    );
  }

  // ----------------------------------------------------
  // 💡 FUNCIÓN DE ENCABEZADO (CON TÍTULO Y FONDO NEGRO)
  // ----------------------------------------------------
  Widget _buildHeader() {
    return Container(
      color: Colors.transparent, // Fondo negro
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '📝', // Emoji de lista de tareas
            style: TextStyle(fontSize: 30),
          ),
          SizedBox(width: 12),
          Text(
            'To Do List',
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
  Widget _buildToDoListTile(
    BuildContext context,
    ToDoItem item,
    ToDoRepository repo,
    Color primaryColor,
  ) {
    // ... (El código de ListTile se mantiene similar, ajustando solo colores a oscuro)
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.startToEnd,
      onDismissed: (direction) {
        repo.deleteToDoItem(item.id);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${item.title} eliminada.')));
      },
      background: Container(
        color: Colors.red.shade600,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        color: Colors.white, // Fondo negro para el item
        child: ListTile(
          onTap: () {
            _openAddEditForm(context, item);
          },
          leading: Checkbox(
            value: item.isDone,
            activeColor: Colors.blue.shade900,
            onChanged: (_) {
              final updatedItem = item.copyWith(isDone: !item.isDone);
              repo.saveToDoItem(updatedItem);
            },
          ),
          title: Text(
            item.title,
            style: TextStyle(
              decoration: item.isDone
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              color: item.isDone ? Colors.grey.shade600 : Colors.black,
            ),
          ),
          trailing: const Icon(Icons.drag_handle, color: Colors.white70),
        ),
      ),
    );
  }
}
