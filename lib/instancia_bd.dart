import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // genera con flutterfire configure o crea manualmente

class InstanciaBD {
  static final InstanciaBD _instance = InstanciaBD._internal();
  factory InstanciaBD() => _instance;
  InstanciaBD._internal();

  FirebaseApp? _app;
  FirebaseFirestore? _firestore;

  Future<void> init() async {
    _app ??= await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    _firestore ??= FirebaseFirestore.instance;
  }

  FirebaseFirestore get db {
    if (_firestore == null) throw Exception('Firestore no inicializado. Llama a init()');
    return _firestore!;
  }

  CollectionReference get tasks => db.collection('tasks');

  Future<DocumentReference> addTask(Map<String, dynamic> data) async {
    return await tasks.add(data);
  }

  Stream<QuerySnapshot> tasksStream() {
    return tasks.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateTask(String id, Map<String, dynamic> data) async {
    await tasks.doc(id).update(data);
  }

  Future<void> deleteTask(String id) async {
    await tasks.doc(id).delete();
  }
}
