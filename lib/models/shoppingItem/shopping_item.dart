import 'package:cloud_firestore/cloud_firestore.dart';

class ShoppingItem {
  // Identificador único del documento en Firestore
  final String id;
  // Nombre del producto (ej: "Leche", "Huevos")
  final String name;
  // Cantidad requerida (ej: 1, 6, 2.5)
  final double quantity;

  // 💡 Campo para la futura funcionalidad de marcar como comprado
  final bool isPurchased;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.isPurchased = false, // Por defecto, no está comprado
  });

  // ----------------------------------------------------
  // 1. MÉTODO PARA CREAR EL OBJETO DESDE FIREBASE
  // ----------------------------------------------------
  factory ShoppingItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;

    // Aseguramos que quantity sea un double (viene como num de Firestore)
    final double itemQuantity = data['quantity'] is num
        ? (data['quantity'] as num).toDouble()
        : 0.0;

    return ShoppingItem(
      id: snapshot.id,
      name: data['name'] as String,
      quantity: itemQuantity,
      isPurchased: data['isPurchased'] as bool? ?? false,
    );
  }

  // ----------------------------------------------------
  // 2. MÉTODO PARA CONVERTIR EL OBJETO A UN MAP PARA FIREBASE
  // ----------------------------------------------------
  Map<String, dynamic> toFirestore() {
    return {"name": name, "quantity": quantity, "isPurchased": isPurchased};
  }

  // ----------------------------------------------------
  // 3. MÉTODO PARA PERMITIR COPIAS (Útil para actualizar el estado)
  // ----------------------------------------------------
  ShoppingItem copyWith({
    String? id,
    String? name,
    double? quantity,
    bool? isPurchased,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }
}
