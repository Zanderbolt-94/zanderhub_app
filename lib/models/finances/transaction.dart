import 'package:cloud_firestore/cloud_firestore.dart'; // Importa Firestore

enum Category {
  // 💡 AÑADIR LA PROPIEDAD 'type' A CADA CATEGORÍA
  food(emoji: '🍔', type: TransactionType.expense),
  house(emoji: '🏠', type: TransactionType.expense),
  leisure(emoji: '🎮', type: TransactionType.expense),
  clothes(emoji: '👕', type: TransactionType.expense),
  gas(emoji: '⛽', type: TransactionType.expense),
  payments(emoji: '💰', type: TransactionType.income), // Esta es la clave
  other(emoji: '💱', type: TransactionType.income); // Esta es la clave

  final String emoji;
  final TransactionType type; // 💡 Nueva propiedad para el tipo

  const Category({required this.emoji, required this.type});
}

enum TransactionType { expense, income }

class Transaction {
  Transaction({
    required this.id,
    required this.title,
    required this.mount,
    required this.category,
    required this.transactionType,
    required this.date,
  });

  final String id;
  final String title;
  final double mount;
  final DateTime date;
  final Category category;
  final TransactionType transactionType;

  // Constructor desde un DocumentSnapshot de Firestore
  factory Transaction.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return Transaction(
      // 🚀 Usamos el ID del documento de Firestore
      id: snapshot.id,
      title: data['title'],
      mount: data['mount'].toDouble(), // Asegura que el número sea double
      date: DateTime.parse(data['date'] as String),
      category: Category.values.byName(data['category']),
      transactionType: TransactionType.values.byName(data['type']),
    );
  }

  // Método para convertir el objeto a un Map para Firestore
  Map<String, dynamic> toFirestore() {
    return {
      "title": title,
      "mount": mount,
      "category": category.name,
      "date": date.toIso8601String(), // Guardamos la fecha como un String ISO
      "type": transactionType.name,
      // Firestore puede guardar DateTime nativamente, pero String es más simple a veces
    };
  }
}
