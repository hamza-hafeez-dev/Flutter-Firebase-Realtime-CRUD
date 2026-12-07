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

  // Add aur Edit dono ke liye ek hi dialog.
  // student null hai = Add, student diya hai = Edit.
  Future<void> _showForm({Student? student}) async {
    final nameC = TextEditingController(text: student?.name ?? '');
    final emailC = TextEditingController(text: student?.email ?? '');
    final classC = TextEditingController(text: student?.classname ?? '');
    final rollC =
        TextEditingController(text: student?.rollnumber.toString() ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(student == null ? 'Add Student' : 'Edit Student'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameC,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: emailC,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: classC,
                decoration: const InputDecoration(labelText: 'Class'),
              ),
              TextField(
                controller: rollC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Roll Number'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameC.text.trim().isEmpty ||
                  int.tryParse(rollC.text.trim()) == null) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(
                      content: Text('Name aur sahi Roll Number zaroori hai')),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final data = Student(
        id: student?.id ?? '',
        name: nameC.text.trim(),
        email: emailC.text.trim(),
        classname:  classC.text.trim(),
        rollnumber: int.parse(rollC.text.trim()),
      );

      try {
        if (student == null) {
          await _service.addStudent(data);
        } else {
          await _service.updateStudent(student.id, data.toMap());
        }
      } catch (e) {
        _showError(e);
      }
    }

    nameC.dispose();
    emailC.dispose();
    classC.dispose();
    rollC.dispose();
  }

  Future<void> _confirmDelete(Student s) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete?'),
        content: Text('${s.name} ko delete karna hai? Wapas nahi aayega.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (yes == true) {
      try {
        await _service.deleteStudent(s.id);
      } catch (e) {
        _showError(e);
      }
    }
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Error: $e')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Student>>(
        stream: _service.getStudents(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = snap.data ?? [];
          if (students.isEmpty) {
            return const Center(child: Text('Koi student nahi'));
          }

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (_, i) {
              final s = students[i];
              return ListTile(
                leading: CircleAvatar(child: Text('${s.rollnumber}')),
                title: Text(s.name),
                subtitle: Text('Class ${s.classname} • ${s.email}'),
                onTap: () => _showForm(student: s),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(s),
                ),
              );
            },
          );
        },
      ),
    );
  }
}