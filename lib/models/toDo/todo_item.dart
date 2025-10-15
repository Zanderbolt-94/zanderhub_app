// todo_item.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class ToDoItem {
  final String id;
  final String title;
  final bool isDone;

  const ToDoItem({required this.id, required this.title, this.isDone = false});

  // ----------------------------------------------------
  // 1. MÉTODO PARA CREAR EL OBJETO DESDE FIREBASE
  // ----------------------------------------------------
  factory ToDoItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;

    return ToDoItem(
      id: snapshot.id,
      title: data['title'] as String,
      isDone: data['isDone'] as bool? ?? false,
    );
  }

  // ----------------------------------------------------
  // 2. MÉTODO PARA CONVERTIR EL OBJETO A UN MAP PARA FIREBASE
  // ----------------------------------------------------
  Map<String, dynamic> toFirestore() {
    return {"title": title, "isDone": isDone};
  }

  // ----------------------------------------------------
  // 3. MÉTODO PARA PERMITIR COPIAS
  // ----------------------------------------------------
  ToDoItem copyWith({String? id, String? title, bool? isDone}) {
    return ToDoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }
}
