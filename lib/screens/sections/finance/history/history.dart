// transactions_list.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/finances/transaction.dart';
import 'package:zanderhub/providers/firebase_transactions_provider.dart';
import 'package:zanderhub/providers/transactions_repository_provider.dart';
import 'package:intl/intl.dart';
// import 'transactions_notifier.dart';

// 💡 Crear un formateador global para la moneda
final currencyFormatter = NumberFormat.currency(
  // Personaliza esto según la convención de tu país:
  locale: 'en_MX', // Usa 'es_MX' o 'es_ES' si usas coma como separador decimal
  symbol: '\$', // El símbolo de la moneda
  decimalDigits: 2, // Muestra dos decimales
);

// 💡 NUEVO: Formateador de Fecha (Ej: Oct 13)
final dateFormatter = DateFormat('MMM d');

// Función auxiliar para capitalizar la primera letra
String _capitalize(String s) {
  if (s.isEmpty) {
    return '';
  }
  // Tomamos la primera letra y la ponemos en mayúscula,
  // y luego añadimos el resto de la cadena.
  return s[0].toUpperCase() + s.substring(1).toLowerCase();
}

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🚀 ESCUCHAR EL STREAM DE FIREBASE
    final transactionsAsyncValue = ref.watch(transactionsStreamProvider);

    return transactionsAsyncValue.when(
      // Estado de Carga Inicial
      loading: () => const Center(child: CircularProgressIndicator()),

      // Estado con Error
      error: (err, stack) => Center(child: Text('Error: $err')),

      // Estado con Datos Exitosos (List<Transactions>)
      data: (transactions) {
        if (transactions.isEmpty) {
          // Mostramos el mensaje, quizás con una invitación a añadir una transacción
          return const Center(
            child: Text('No transactions added yet!, try adding one!'),
          );
        }

        // 🆕 1. CÁLCULO DEL BALANCE (NET TOTAL)
        double totalIncome = 0;
        double totalExpense = 0;

        for (var transaction in transactions) {
          if (transaction.transactionType == TransactionType.income) {
            totalIncome += transaction.mount;
          } else {
            totalExpense += transaction.mount;
          }
        }

        final netTotal = totalIncome - totalExpense;
        // Color del balance general: verde si es positivo, rojo si es negativo
        final balanceColor = netTotal >= 0
            ? Colors.green.shade700
            : Colors.red.shade700;

        // 🆕 2. USAMOS UN LISTVIEW CON UN ENCABEZADO FIJO
        // En lugar de ListView.builder, usamos ListView y colocamos el encabezado primero.
        return ListView(
          children: [
            // 🆕 WIDGET DE RESUMEN (HEADER)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Net Total (Balance)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  Text(
                    currencyFormatter.format(
                      netTotal.abs(),
                    ), // abs() para no mostrar el doble signo
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color:
                          balanceColor, // 🟢🔴 Color según si es positivo o negativo
                    ),
                  ),
                  const Divider(height: 30),
                ],
              ),
            ),

            // 🆕 WIDGET DE LISTA DE TRANSACCIONES (Los items ya creados)
            // Usamos un loop .map().toList() en lugar de ListView.builder
            ...transactions.map((transaction) {
              final isIncome =
                  transaction.transactionType == TransactionType.income;
              final categoryEmoji = transaction.category.emoji;
              final displayColor = isIncome
                  ? Colors.green.shade600
                  : Colors.red.shade600;

              return Dismissible(
                // 1. CLAVE ÚNICA: Es fundamental para el widget Dismissible
                key: ValueKey(transaction.id),

                // 2. DIRECCIÓN: Deslizar solo de izquierda a derecha (startToEnd)
                direction: DismissDirection.startToEnd,

                // 3. FONDO: El color rojo y el ícono de eliminar
                background: Container(
                  color: Colors.red.shade700,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 20),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                // 4. LÓGICA DE ELIMINACIÓN: Llama al repositorio de Firebase
                onDismissed: (direction) {
                  // 1. Guardamos el objeto completo para la función UNDO
                  final deletedTransaction = transaction;
                  final deletedTitle = transaction.title;
                  final deletedId = transaction.id;

                  // 🚨 Llamada a la función de eliminación en el repositorio
                  ref
                      .read(transactionRepositoryProvider)
                      .deleteTransaction(deletedId);

                  // Muestra un SnackBar
                  // 3. LIMPIAMOS SNACKBARS ANTERIORES Y MOSTRAMOS EL NUEVO
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Transaction "$deletedTitle" deleted.'),
                      duration: const Duration(
                        seconds: 5,
                      ), // El usuario tiene 5 segundos para deshacer
                      action: SnackBarAction(
                        label: 'UNDO',
                        textColor: Colors.amber, // Color de aviso
                        onPressed: () {
                          // 4. LÓGICA UNDO: Volver a guardar el objeto completo.
                          // Esto creará un nuevo documento en Firestore (con un nuevo ID)
                          ref
                              .read(transactionRepositoryProvider)
                              .addTransaction(deletedTransaction);
                        },
                      ),
                    ),
                  );
                },

                // 5. CHILD: El contenido que se desliza (tu ListTile)
                child: ListTile(
                  leading: Text(
                    categoryEmoji,
                    style: const TextStyle(fontSize: 30),
                  ),
                  title: Text(transaction.title),
                  subtitle: Text(
                    // 🔴 CONCATENACIÓN: Categoría + Fecha Formateada
                    '${_capitalize(transaction.category.name)} • ${dateFormatter.format(transaction.date)}',
                  ),
                  trailing: Text(
                    currencyFormatter.format(transaction.mount.abs()),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: displayColor,
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
