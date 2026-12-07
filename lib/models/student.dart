class Student {
  final String id;
  final String name;
  final String email;
  final String classname;
  final int rollnumber;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.classname,
    required this.rollnumber,
  });

  factory Student.fromMap(String id, Map<dynamic, dynamic> map) {
    return Student(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      classname: map['className'] ?? '',
      rollnumber: map['rollNumber'] ?? 0,
    );
  }

  Map<String, Object?> toMap() => {
    'name': name,
    'email': email,
    'className': classname,
    'rollNumber': rollnumber,
  };
}
