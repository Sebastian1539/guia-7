import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'instancia_bd.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await InstanciaBD().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Firestore - ToDo',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final InstanciaBD _bd = InstanciaBD();

  void _showTaskForm({DocumentSnapshot? doc}) {
    final isEdit = doc != null;
    final titleCtrl = TextEditingController(text: isEdit ? (doc!['title'] ?? '') : '');
    final descCtrl = TextEditingController(text: isEdit ? (doc['description'] ?? '') : '');
    DateTime selectedDate = isEdit && doc['dueDate'] != null
        ? (doc['dueDate'] as Timestamp).toDate()
        : DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setInnerState) {
        return AlertDialog(
          title: Text(isEdit ? 'Editar tarea' : 'Nueva tarea'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Título')),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Fecha: ${DateFormat('yyyy-MM-dd').format(selectedDate)}'),
                    const Spacer(),
                    TextButton(
                      child: const Text('Cambiar'),
                      onPressed: () async {
                        final dt = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (dt != null) {
                          setInnerState(() {
                            selectedDate = dt;
                          });
                        }
                      },
                    )
                  ],
                )
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final data = {
                  'title': titleCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'dueDate': Timestamp.fromDate(selectedDate),
                  'completed': isEdit ? (doc!['completed'] ?? false) : false,
                  'createdAt': isEdit ? doc!['createdAt'] : FieldValue.serverTimestamp(),
                };

                if (isEdit) {
                  await _bd.updateTask(doc!.id, data);
                } else {
                  await _bd.addTask(data);
                }

                Navigator.pop(context);
              },
              child: Text(isEdit ? 'Actualizar' : 'Guardar'),
            )
          ],
        );
      }),
    );
  }

  Widget _buildList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _bd.tasksStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('Error al cargar tareas'));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('No hay tareas. Agrega una.'));

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final completed = data['completed'] ?? false;
            final dueDate = data['dueDate'] != null ? (data['dueDate'] as Timestamp).toDate() : null;

            return Card(
              child: ListTile(
                leading: Checkbox(
                  value: completed,
                  onChanged: (v) async {
                    await _bd.updateTask(doc.id, {'completed': v ?? false});
                  },
                ),
                title: Text(data['title'] ?? 'Sin título', style: TextStyle(decoration: completed ? TextDecoration.lineThrough : null)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((data['description'] ?? '').toString().isNotEmpty) Text(data['description'] ?? ''),
                    if (dueDate != null) Text('Vence: ${DateFormat('yyyy-MM-dd').format(dueDate)}'),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') _showTaskForm(doc: doc);
                    if (value == 'delete') await _bd.deleteTask(doc.id);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Editar')),
                    const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                  ],
                ),
                onTap: () => _showTaskForm(doc: doc),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('To-Do Firestore')),
      body: _buildList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
