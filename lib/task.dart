import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  String? id;
  String title;
  String? description;
  DateTime? dueDate;
  bool completed;
  Timestamp? createdAt;

  Task({
    this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.completed = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description ?? '',
        'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
        'completed': completed,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      };

  factory Task.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Task(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      dueDate: data['dueDate'] != null ? (data['dueDate'] as Timestamp).toDate() : null,
      completed: data['completed'] ?? false,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }
}
