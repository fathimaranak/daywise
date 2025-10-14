import 'package:hive/hive.dart';
part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  DateTime? scheduledTime;

  Task({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.scheduledTime,
  });
}
