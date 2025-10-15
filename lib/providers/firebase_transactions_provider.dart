import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/finances/transaction.dart'
    as model; // import 'data_models.dart';

// 🚀 Instancia global de Firebase Firestore
final FirebaseFirestore _firestore = FirebaseFirestore.instance;

// 🚀 StreamProvider: Escucha los gastos en tiempo real
final transactionsStreamProvider =
    StreamProvider.autoDispose<List<model.Transaction>>((ref) {
      // 1. Obtener la referencia a la colección de 'transactions'
      final transactionsRef = _firestore
          .collection('transactions')
          // 2. Ordenar por fecha para tener los más recientes primero
          .orderBy('date', descending: true)
          // 3. Usar el conversor para mapear los documentos a objetos Transactions
          .withConverter(
            fromFirestore: model.Transaction.fromFirestore,
            toFirestore: (model.Transaction transaction, _) =>
                transaction.toFirestore(),
          );

      // 4. Retornar el stream de los snapshots (que Riverpod gestionará)
      return transactionsRef.snapshots().map((snapshot) {
        return snapshot.docs.map((doc) => doc.data()).toList();
      });
    });
