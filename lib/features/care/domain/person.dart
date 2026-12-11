import 'package:equatable/equatable.dart';

class Person extends Equatable {
  const Person({
    required this.id,
    required this.name,
    required this.age,
    required this.relation,
    required this.room,
    required this.status,
    required this.attention,
  });
  final String id, name, relation, room, status;
  final int age;
  final bool attention;
  String get initials => name
      .split(' ')
      .take(2)
      .map((e) => e.isEmpty ? '' : e[0])
      .join()
      .toUpperCase();
  @override
  List<Object?> get props => [id, name, age, relation, room, status, attention];
}
