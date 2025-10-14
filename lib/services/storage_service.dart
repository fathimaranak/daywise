import 'package:hive/hive.dart';
import '../models/task.dart';

class StorageService {
  static const String taskBox = "tasks_box";

  Future<void> saveTask(Task task) async {
    var box = await Hive.openBox<Task>(taskBox);
    await box.put(task.id, task);
  }

  Future<void> deleteTask(Task task) async {
    var box = await Hive.openBox<Task>(taskBox);
    await task.delete();
  }

  Future<List<Task>> loadTasks() async {
    var box = await Hive.openBox<Task>(taskBox);
    return box.values.toList();
  }
}
