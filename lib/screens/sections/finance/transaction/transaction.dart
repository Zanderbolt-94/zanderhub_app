// ignore_for_file: avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/finances/transaction.dart' as model;
import 'package:zanderhub/providers/transactions_repository_provider.dart';

import 'package:zanderhub/widgets_UI/custom_input_field.dart';
import 'package:zanderhub/widgets_UI/header_icon_title.dart';

class TransactionPage extends ConsumerStatefulWidget {
  const TransactionPage({super.key});

  @override
  // 🚀 CAMBIO 2: Usa ConsumerState
  ConsumerState<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends ConsumerState<TransactionPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  bool _isIncome = false;

  // Variables para guardar los datos capturados
  String _enteredTitle = '';
  double _enteredMount = 0.0;
  model.Category _selectedCategory = model.Category.food; // Valor por defecto

  // Función de envío del formulario
  void _submitTransaction() async {
    // 1. Validar todos los campos del formulario
    final isValid = _formKey.currentState!.validate();

    if (!isValid) {
      // Si la validación falla, los mensajes de error se muestran en los campos
      // Snackbar de Alerta
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          // 🚀 CAMBIO CLAVE AQUÍ: Usar un Row para combinar Icon y Text
          content: Row(
            children: [
              // 1. Icono de advertencia
              const Icon(
                Icons.warning_amber, // O el icono que desees
                color: Colors.white,
              ),
              const SizedBox(width: 8), // Espacio entre el icono y el texto
              // 2. Texto del mensaje, envuelto en Expanded para manejar el desbordamiento
              const Expanded(
                child: Text(
                  'Please verify the captured data',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor:
              Colors.orange.shade600, // Color para indicar advertencia
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // 2. Si la validación es correcta, se guardan los valores del form.
    _formKey.currentState!.save();

    setState(() {
      _isSaving = true;
    });

    try {
      // 1. Crear la instancia de Transaction (solo para la conversión)
      final transactionToSave = model.Transaction(
        // Generar un ID temporal, aunque Firestore lo reemplazará
        id: 'temp',
        title: _enteredTitle,
        mount: _enteredMount,
        category: _selectedCategory,
        date: DateTime.now(),
        transactionType: _isIncome
            ? model.TransactionType.income
            : model.TransactionType.expense,
      );

      // 💡 2.USAR EL REPOSITORIO
      await ref
          .read(transactionRepositoryProvider)
          .addTransaction(transactionToSave);

      // 3.Mostrar Snackbar de éxito
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              // 1. Icono de Éxito
              const Icon(
                Icons.check, // O el icono que desees
                color: Colors.white,
              ),
              const SizedBox(width: 8), // Espacio entre el icono y el texto
              // 2. Texto del mensaje, envuelto en Expanded para manejar el desbordamiento
              const Expanded(
                child: Text(
                  'Transaction added succesfully!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
          backgroundColor:
              Colors.green.shade600, // Color para indicar advertencia
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      // Manejar errores de Firebase (ej: permisos, conexión)
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving transaction: $e'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }

    // Opcional: Limpiar el formulario después del envío exitoso
    _formKey.currentState!.reset();
  }

  @override
  Widget build(BuildContext context) {
    // 💡 Suponiendo que 'primaryColor' es tu verde (Income Color)

    // Color para los Egresos (Expense Color)
    final Color expenseColor = Colors.orange.shade700;
    final Color subtleExpenseColor = Colors.orange.shade100;

    // Colores usados para un estilo limpio y coherente
    final Color primaryColor = Colors.green.shade900;
    final Color subtleColor = Colors.green.shade100;

    // Función de ayuda para obtener el color basado en el estado
    Color getTransactionColororyPage(bool isIncome, {bool isSubtle = false}) {
      if (isIncome) {
        return isSubtle
            ? subtleColor
            : primaryColor; // Usando tus variables existentes
      } else {
        return isSubtle ? subtleExpenseColor : expenseColor;
      }
    }

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          // Para evitar problemas de desbordamiento en teclados
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header Icon and Title
              HeaderIconTitle(
                icon: Icons.payment,
                iconColor: getTransactionColororyPage(_isIncome),
                circleColor: getTransactionColororyPage(
                  _isIncome,
                  isSubtle: true,
                ),
              ),
              Text(
                _isIncome ? "Add a new Income" : "Add a new Expense",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: getTransactionColororyPage(_isIncome),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              // 2. SWITCH para cambiar el tipo de transacción
              SwitchListTile(
                title: Text(
                  _isIncome ? "Income" : "Expense",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: getTransactionColororyPage(_isIncome),
                  ),
                ),
                value: _isIncome,
                onChanged: (bool newValue) {
                  setState(() {
                    _isIncome = newValue;
                    // 🔴 CORRECCIÓN: RESETEAR LA CATEGORÍA AL VALOR PREDETERMINADO DEL NUEVO TIPO
                    if (_isIncome) {
                      // Si cambia a Income, la única opción es 'payments'.
                      _selectedCategory = model.Category.payments;
                    } else {
                      // Si cambia a Expense, usamos 'food' como valor por defecto.
                      _selectedCategory = model.Category.food;
                    }

                    // ⚠️ ADICIÓN CLAVE para evitar el error:
                    // Si estamos editando, y la categoría actual no coincide con el nuevo tipo,
                    // también debemos resetear. (Esto es redundante pero robustece el initState y el switch)
                  });
                },
                secondary: Icon(
                  _isIncome ? Icons.attach_money : Icons.money_off,
                  color: getTransactionColororyPage(_isIncome),
                ),
                activeThumbColor: getTransactionColororyPage(true),
              ),

              const SizedBox(height: 20),

              // 3. Description
              CustomInputField(
                labelText: "Description",
                icon: Icons.edit_note,
                primaryGreen: getTransactionColororyPage(_isIncome),
                subtleColor: getTransactionColororyPage(_isIncome),
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please, enter a valid description';
                  }
                  return null;
                },
                onSaved: (value) {
                  _enteredTitle = value!;
                },
              ),

              // 4. Amount
              CustomInputField(
                labelText: "Amount (\$)",
                icon: Icons.monetization_on,
                primaryGreen: getTransactionColororyPage(_isIncome),
                subtleColor: getTransactionColororyPage(_isIncome),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please, add an amount.';
                  }
                  final mount = double.tryParse(value);
                  if (mount == null || mount <= 0) {
                    return 'The amount cant be Zero or less.';
                  }
                  return null;
                },
                onSaved: (value) {
                  // Reemplazamos la coma por punto si es necesario y parseamos a double
                  _enteredMount = double.parse(value!.replaceAll(',', '.'));
                },
              ),

              // 5. Input: Category
              DropdownButtonFormField<model.Category>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: "Categoría",
                  labelStyle: TextStyle(
                    color: _isIncome ? primaryColor : expenseColor,
                  ),
                  // Mantenemos el estilo limpio de tu CustomInputField
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide(
                      color: _isIncome ? subtleColor : subtleExpenseColor,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide(
                      color: _isIncome ? subtleColor : subtleExpenseColor,
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide(
                      color: _isIncome ? subtleColor : subtleExpenseColor,
                      width: 2.0,
                    ),
                  ),
                ),
                items: model.Category.values
                    // 💡 Filtramos las categorías
                    .where((category) {
                      // Si el switch está en 'Income' (_isIncome es true), solo mostramos 'payments'.
                      if (_isIncome) {
                        return category.type == model.TransactionType.income;
                      }
                      // Si está en 'Expense' (_isIncome es false), solo mostramos 'expense'.
                      else {
                        return category.type == model.TransactionType.expense;
                      }
                    })
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(
                          '${category.emoji} ${category.name[0].toUpperCase() + category.name.substring(1)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (model.Category? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  }
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please, select a category.';
                  }
                  return null;
                },
                onSaved: (value) {
                  _selectedCategory = value!;
                },
              ),
              const SizedBox(height: 30),

              // 4. Botón de Envío
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _submitTransaction,
                icon: Icon(_isSaving ? Icons.refresh : Icons.send),
                label: Text(
                  _isSaving
                      ? "Saving..."
                      : _isIncome
                      ? "Save income"
                      : "Save expense",
                  style: TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: getTransactionColororyPage(_isIncome),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
