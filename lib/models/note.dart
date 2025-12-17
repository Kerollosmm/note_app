import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'note.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String body;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  @HiveField(5)
  List<String> tags;

  Note({
    String? id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
  }) : id = id ?? const Uuid().v4();

  factory Note.create({required String title, required String body, List<String> tags = const []}) {
    final now = DateTime.now();
    return Note(
      title: title,
      body: body,
      createdAt: now,
      updatedAt: now,
      tags: tags,
    );
  }
}
