import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_realtime_db/models/student.dart';

class StudentService {
  final ref = FirebaseDatabase.instance.ref('students');

  // Data Create Karna:
  Future<void> addStudent(Student student) async {
    final newRef = ref.push();
    await newRef.set(student.toMap());
  }

  // Data Read (Live):
  Stream<List<Student>> getStudents() {
    return ref.onValue.map((event) {
      final list = <Student>[];
      for (final child in event.snapshot.children) {
        list.add(
          Student.fromMap(child.key!, child.value as Map<dynamic, dynamic>),
        );
      }
      return list;
    });
  }

  // Simple Time Data Read:
  Future<Student?> getStudent(String id) async {
    final snap = await ref.child(id).get();
    if (!snap.exists) return null;
    return Student.fromMap(id, snap.value as Map<dynamic, dynamic>);
  }

  // Data Update Karna:
  Future<void> updateStudent(String id, Map<String, Object?> changes) async {
    await ref.child(id).update(changes);
  }

  // Data Remove Karna:
  Future<void> deleteStudent(String id) async {
    await ref.child(id).remove();
  }
}
