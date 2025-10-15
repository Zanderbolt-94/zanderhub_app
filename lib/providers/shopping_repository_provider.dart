import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/shoppingItem/shopping_item.dart'; // Asegúrate de que esta sea la ruta correcta

// 💡 1. Proveedor del repositorio de la lista de compras
final shoppingRepositoryProvider = Provider((ref) {
  return ShoppingRepository(FirebaseFirestore.instance);
});

class ShoppingRepository {
  // ignore: unused_field
  final FirebaseFirestore _firestore;
  // Referencia a la colección 'shopping_items'
  final CollectionReference _shoppingCollection;

  ShoppingRepository(this._firestore)
    : _shoppingCollection = _firestore.collection('shopping_items');

  // ----------------------------------------------------
  // A. STREAM: Leer todos los ítems en tiempo real
  // ----------------------------------------------------
  Stream<List<ShoppingItem>> getShoppingItems() {
    // Ordenamos por la propiedad 'isPurchased' (para poner los comprados al final)
    return _shoppingCollection
        .orderBy('isPurchased', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            // Usamos el fromFirestore que definiste en el modelo
            return ShoppingItem.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
              null,
            );
          }).toList();
        });
  }

  // ----------------------------------------------------
  // B. ADD/UPDATE: Añadir un ítem nuevo o actualizar uno existente
  // ----------------------------------------------------
  Future<void> saveShoppingItem(ShoppingItem item) async {
    // Usamos el ID del item. Si es nuevo, debe tener un ID temporal (ej: 'temp')
    // Si item.id es 'temp', Firestore asignará un nuevo ID con .add()
    if (item.id == 'temp') {
      await _shoppingCollection.add(item.toFirestore());
    } else {
      // Si el ID existe, lo actualizamos con .set()
      await _shoppingCollection.doc(item.id).set(item.toFirestore());
    }
  }

  // ----------------------------------------------------
  // C. DELETE: Eliminar un ítem
  // ----------------------------------------------------
  Future<void> deleteShoppingItem(String itemId) async {
    await _shoppingCollection.doc(itemId).delete();
  }
}

// 💡 2. Proveedor que emite la lista de ítems en tiempo real
final shoppingListStreamProvider =
    StreamProvider.autoDispose<List<ShoppingItem>>((ref) {
      final repo = ref.watch(shoppingRepositoryProvider);
      return repo.getShoppingItems();
    });
