import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zanderhub/models/toDo/todo_item.dart'; // Asegura la ruta

// 💡 1. Proveedor del repositorio de tareas
final todoRepositoryProvider = Provider((ref) {
  return ToDoRepository(FirebaseFirestore.instance);
});

class ToDoRepository {
  final FirebaseFirestore _firestore;
  // Referencia a la colección 'todo_items'
  final CollectionReference _todoCollection;

  ToDoRepository(this._firestore)
    : _todoCollection = _firestore.collection('todo_items');

  // ----------------------------------------------------
  // A. STREAM: Leer todas las tareas en tiempo real (Read)
  // ----------------------------------------------------
  Stream<List<ToDoItem>> getToDoItems() {
    // Ordenamos primero por el estado 'isDone' (no completadas primero)
    // y luego por la hora de creación (si tienes un campo 'createdAt')
    return _todoCollection.orderBy('isDone', descending: false).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          return ToDoItem.fromFirestore(
            doc as DocumentSnapshot<Map<String, dynamic>>,
            null,
          );
        }).toList();
      },
    );
  }

  // ----------------------------------------------------
  // B. SAVE: Añadir o actualizar una tarea (Create/Update)
  // ----------------------------------------------------
  Future<void> saveToDoItem(ToDoItem item) async {
    // Si el ID es temporal (ej: 'temp') o nuevo, creamos un nuevo documento.
    // Usaremos 'temp' como convención para indicar que es una nueva creación.
    if (item.id == 'temp') {
      await _todoCollection.add(item.toFirestore());
    } else {
      // Si el ID existe, lo actualizamos.
      await _todoCollection.doc(item.id).set(item.toFirestore());
    }
  }

  // ----------------------------------------------------
  // C. DELETE: Eliminar una tarea (Delete)
  // ----------------------------------------------------
  Future<void> deleteToDoItem(String itemId) async {
    await _todoCollection.doc(itemId).delete();
  }
}

// 💡 2. Proveedor del Stream de la lista de tareas
final todoListStreamProvider = StreamProvider.autoDispose<List<ToDoItem>>((
  ref,
) {
  final repo = ref.watch(todoRepositoryProvider);
  return repo.getToDoItems();
});
