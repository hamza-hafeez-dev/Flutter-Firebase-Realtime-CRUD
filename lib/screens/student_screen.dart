import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/student_service.dart';

// Colors ek jagah, taake baad mein badalna asaan ho
class AppColors {
  static const bg = Color(0xFFF6F3EE);
  static const ink = Color(0xFF1F2A24);
  static const muted = Color(0xFF7A837D);
  static const accent = Color(0xFF2F5D50);
  static const card = Colors.white;
  static const line = Color(0xFFE6E1D8);
}

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _service = StudentService();
  String _query = '';
  String? _classFilter; // null = All

  Future<void> _openForm({Student? student}) async {
    final result = await showModalBottomSheet<Student>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _StudentForm(student: student),
    );

    if (result == null) return;

    try {
      if (student == null) {
        await _service.addStudent(result);
      } else {
        await _service.updateStudent(student.id, result.toMap());
      }
    } catch (e) {
      _showError(e);
    }
  }

  Future<bool> _confirmDelete(Student s) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete student?'),
        content: Text('${s.name} hamesha ke liye delete ho jayega.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (yes != true) return false;
    try {
      await _service.deleteStudent(s.id);
    } catch (e) {
      _showError(e);
    }
    // false isliye ke asli removal stream se hoga
    return false;
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Error: $e')));
  }

  List<Student> _applyFilters(List<Student> all) {
    final q = _query.trim().toLowerCase();
    final list = all.where((s) {
      final matchesClass = _classFilter == null || s.classname == _classFilter;
      final matchesQuery = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.email.toLowerCase().contains(q) ||
          s.rollnumber.toString().contains(q);
      return matchesClass && matchesQuery;
    }).toList();
    list.sort((a, b) => a.rollnumber.compareTo(b.rollnumber));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        icon: const Icon(Icons.add),
        label: const Text('Add student'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                'Students',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search name, email or roll no.',
                  prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Student>>(
                stream: _service.getStudents(),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(child: Text('Error: ${snap.error}'));
                  }
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.accent),
                    );
                  }

                  final all = snap.data ?? [];
                  final classes = all.map((s) => s.classname).toSet().toList()
                    ..sort();
                  final shown = _applyFilters(all);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ClassChips(
                        classes: classes,
                        selected: _classFilter,
                        onSelected: (c) => setState(() => _classFilter = c),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                        child: Text(
                          '${shown.length} of ${all.length} students',
                          style: const TextStyle(
                              color: AppColors.muted, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: shown.isEmpty
                            ? _EmptyState(hasData: all.isNotEmpty)
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 96),
                                itemCount: shown.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final s = shown[i];
                                  return Dismissible(
                                    key: ValueKey(s.id),
                                    direction: DismissDirection.endToStart,
                                    confirmDismiss: (_) => _confirmDelete(s),
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding:
                                          const EdgeInsets.only(right: 24),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade700,
                                        borderRadius:
                                            BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.white),
                                    ),
                                    child: _StudentCard(
                                      student: s,
                                      onTap: () => _openForm(student: s),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Class filter chips ----------
class _ClassChips extends StatelessWidget {
  final List<String> classes;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _ClassChips({
    required this.classes,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, bool isOn, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: isOn,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          selectedColor: AppColors.accent,
          backgroundColor: AppColors.card,
          side: BorderSide(color: isOn ? AppColors.accent : AppColors.line),
          labelStyle: TextStyle(
            color: isOn ? Colors.white : AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          chip('All', selected == null, () => onSelected(null)),
          for (final c in classes)
            chip('Class $c', selected == c, () => onSelected(c)),
        ],
      ),
    );
  }
}

// ---------- Student card ----------
class _StudentCard extends StatelessWidget {
  final Student student;
  final VoidCallback onTap;

  const _StudentCard({required this.student, required this.onTap});

  // Class ke hisaab se halka sa fark, lekin sab colors muted rakhe hain
  static const _palette = [
    Color(0xFF2F5D50),
    Color(0xFF8A5A44),
    Color(0xFF4A5D7A),
    Color(0xFF7A6A3A),
    Color(0xFF6B4E71),
  ];

  @override
  Widget build(BuildContext context) {
    final color =
        _palette[student.classname.hashCode.abs() % _palette.length];
    final initial =
        student.name.isNotEmpty ? student.name[0].toUpperCase() : '?';

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  initial,
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      student.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Class ${student.classname}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${student.rollnumber}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Empty state ----------
class _EmptyState extends StatelessWidget {
  final bool hasData;
  const _EmptyState({required this.hasData});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasData ? Icons.search_off : Icons.groups_outlined,
            size: 56,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            hasData ? 'Koi match nahi mila' : 'Abhi koi student nahi',
            style: const TextStyle(fontSize: 16, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

// ---------- Add / Edit form (bottom sheet) ----------
class _StudentForm extends StatefulWidget {
  final Student? student;
  const _StudentForm({this.student});

  @override
  State<_StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<_StudentForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _class;
  late final TextEditingController _roll;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _name = TextEditingController(text: s?.name ?? '');
    _email = TextEditingController(text: s?.email ?? '');
    _class = TextEditingController(text: s?.classname ?? '');
    _roll = TextEditingController(text: s?.rollnumber.toString() ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _class.dispose();
    _roll.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Student(
        id: widget.student?.id ?? '',
        name: _name.text.trim(),
        email: _email.text.trim(),
        classname: _class.text.trim(),
        rollnumber: int.parse(_roll.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.student != null;

    return Padding(
      // keyboard khulne par form upar uth jaye
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEdit ? 'Edit student' : 'New student',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: _dec('Name', Icons.person_outline),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name likho' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: _dec('Email', Icons.mail_outline),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _class,
                      decoration: _dec('Class', Icons.school_outlined),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Class likho'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _roll,
                      keyboardType: TextInputType.number,
                      decoration: _dec('Roll no.', Icons.tag),
                      validator: (v) => int.tryParse((v ?? '').trim()) == null
                          ? 'Number likho'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: Text(isEdit ? 'Save changes' : 'Add student'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}