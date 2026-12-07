import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../services/student_service.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _service = StudentService();

  // Add aur Edit dono: student null = Add, warna Edit
  Future<void> _showForm({Student? student}) async {
    final name = TextEditingController(text: student?.name ?? '');
    final email = TextEditingController(text: student?.email ?? '');
    final cls = TextEditingController(text: student?.classname ?? '');
    final roll = TextEditingController(text: student?.rollnumber.toString() ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(student == null ? 'Add Student' : 'Edit Student'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: cls, decoration: const InputDecoration(labelText: 'Class')),
              TextField(
                controller: roll,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Roll Number'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );

    if (ok == true) {
      final data = Student(
        id: student?.id ?? '',
        name: name.text.trim(),
        email: email.text.trim(),
        classname: cls.text.trim(),
        rollnumber: int.tryParse(roll.text.trim()) ?? 0,
      );
      if (student == null) {
        await _service.addStudent(data);
      } else {
        await _service.updateStudent(student.id, data.toMap());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F3EE),
      appBar: AppBar(
        title: const Text('Students'),
        backgroundColor: const Color(0xFF2F5D50),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2F5D50),
        foregroundColor: Colors.white,
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Student>>(
        stream: _service.getStudents(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final students = snap.data!;
          if (students.isEmpty) return const Center(child: Text('Koi student nahi'));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: students.length,
            itemBuilder: (_, i) {
              final s = students[i];
              return Card(
                color: Colors.white,
                elevation: 0,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF2F5D50),
                    foregroundColor: Colors.white,
                    child: Text(s.name.isNotEmpty ? s.name[0] : '?'),
                  ),
                  title: Text(s.name),
                  subtitle: Text('Class ${s.classname} • Roll #${s.rollnumber}\n${s.email}'),
                  isThreeLine: true,
                  onTap: () => _showForm(student: s),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _service.deleteStudent(s.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}