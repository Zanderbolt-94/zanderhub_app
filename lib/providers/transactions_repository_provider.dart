// En transaction_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/finances/transaction.dart' as model;

class TransactionRepository {
  final FirebaseFirestore _firestore;

  TransactionRepository(this._firestore);

  // 🔴 FUNCIÓN PARA AGREGAR UNA NUEVA TRANSACCIÓN
  Future<void> addTransaction(model.Transaction transaction) async {
    // 1. Obtener la referencia a la colección
    final collectionRef = _firestore.collection('transactions');

    try {
      // 2. Usar add() para crear un nuevo documento con un ID automático
      await collectionRef.add(transaction.toFirestore());
    } catch (e) {
      throw Exception('Failed to add transaction: $e');
    }
  }

  // 🔴 FUNCIÓN PARA ELIMINAR UNA TRANSACCIÓN (la que necesitas para Dismissible)
  Future<void> deleteTransaction(String transactionId) async {
    try {
      // 1. Accede a la colección 'transactions'
      // 2. Selecciona el documento por su ID
      await _firestore.collection('transactions').doc(transactionId).delete();
    } catch (e) {
      throw Exception('Failed to delete transaction: $e');
    }
  }
}

// 🚀 EXPOSICIÓN DEL REPOSITORIO CON RIVERPOD
final transactionRepositoryProvider = Provider((ref) {
  // Inicializa el repositorio con la instancia de Firebase
  return TransactionRepository(FirebaseFirestore.instance);
});
