import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A participant splitting the bill.
class Person {
  final String id;
  String name;

  Person({String? id, required this.name}) : id = id ?? _uuid.v4();

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory Person.fromJson(Map<String, dynamic> json) =>
      Person(id: json['id'] as String, name: json['name'] as String);
}
