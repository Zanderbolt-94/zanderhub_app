import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/shoppingItem/shopping_item.dart';
import 'package:zanderhub/providers/shopping_repository_provider.dart'; // Asegura la ruta

class ShoppingItemForm extends ConsumerStatefulWidget {
  const ShoppingItemForm({super.key});

  @override
  ConsumerState<ShoppingItemForm> createState() => _ShoppingItemFormState();
}

class _ShoppingItemFormState extends ConsumerState<ShoppingItemForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  String _enteredName = '';
  double _enteredQuantity = 0.0;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _submitItem() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) return;

    _formKey.currentState!.save();

    setState(() {
      _isSaving = true;
    });

    try {
      // Crear el nuevo ítem. Usamos 'temp' para que el repositorio sepa que es una CREACIÓN.
      final newItem = ShoppingItem(
        id: 'temp',
        name: _enteredName,
        quantity: _enteredQuantity,
        isPurchased: false,
      );

      // 💡 Guardar usando el repositorio
      await ref.read(shoppingRepositoryProvider).saveShoppingItem(newItem);

      // Cerrar el formulario al guardar con éxito
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item added to shopping list!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving item: $e')));
      }
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
          children: [
            const Text(
              'Add New Item',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // 1. Nombre del Ítem
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Item Name'),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a name.';
                }
                return null;
              },
              onSaved: (value) {
                _enteredName = value!;
              },
            ),
            const SizedBox(height: 16),

            // 2. Cantidad
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity (e.g., 1, 0.5, 2.5)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a quantity.';
                }
                final quantity = double.tryParse(value);
                if (quantity == null || quantity <= 0) {
                  return 'Quantity must be a valid number greater than zero.';
                }
                return null;
              },
              onSaved: (value) {
                // Manejo de comas/puntos si es necesario (asumo punto como decimal para simplicity)
                _enteredQuantity = double.parse(value!.replaceAll(',', '.'));
              },
            ),
            const SizedBox(height: 24),

            // 3. Botón de Guardar
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _submitItem,
              icon: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_shopping_cart),
              label: Text(_isSaving ? 'Adding...' : 'Add Item'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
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
