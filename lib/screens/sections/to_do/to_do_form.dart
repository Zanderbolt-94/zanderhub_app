import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/toDo/todo_item.dart';
import 'package:zanderhub/providers/todo_repository_provider.dart';

class ToDoForm extends ConsumerStatefulWidget {
  // Recibimos la tarea a editar (opcional)
  final ToDoItem? itemToEdit;

  const ToDoForm({super.key, this.itemToEdit});

  @override
  ConsumerState<ToDoForm> createState() => _ToDoFormState();
}

class _ToDoFormState extends ConsumerState<ToDoForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();

  String _enteredTitle = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // 💡 LÓGICA DE EDICIÓN: Si recibimos un ítem, inicializamos el campo.
    if (widget.itemToEdit != null) {
      _titleController.text = widget.itemToEdit!.title;
      _enteredTitle = widget.itemToEdit!.title;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;

    _formKey.currentState!.save();

    setState(() {
      _isSaving = true;
    });

    try {
      final isEditing = widget.itemToEdit != null;

      // Usar ID existente si es edición, o un ID temporal ('temp') si es creación.
      final String itemId = isEditing ? widget.itemToEdit!.id : 'temp';

      // Mantener el estado de 'isDone' si es edición, si no, por defecto es false.
      final bool currentIsDone = isEditing ? widget.itemToEdit!.isDone : false;

      // 1. Crear el ítem a guardar
      final itemToSave = ToDoItem(
        id: itemId,
        title: _enteredTitle.trim(),
        isDone: currentIsDone,
      );

      // 2. Guardar usando el repositorio (maneja Add o Update según el ID)
      await ref.read(todoRepositoryProvider).saveToDoItem(itemToSave);

      // 3. Cerrar y mostrar feedback
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? 'Tarea actualizada.' : 'Tarea agregada.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar la tarea: $e')),
        );
      }
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itemToEdit != null;
    final String title = isEditing ? 'Editar Tarea' : 'Nueva Tarea';
    final String buttonLabel = isEditing ? 'Guardar Cambios' : 'Añadir Tarea';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Campo de texto
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Descripción de la Tarea',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty ||
                    value.trim().length < 3) {
                  return 'La descripción debe tener al menos 3 caracteres.';
                }
                return null;
              },
              onSaved: (value) {
                _enteredTitle = value!;
              },
            ),
            const SizedBox(height: 24),

            // Botón de Guardar
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _submitForm,
              icon: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(isEditing ? Icons.save : Icons.add),
              label: Text(_isSaving ? 'Guardando...' : buttonLabel),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
