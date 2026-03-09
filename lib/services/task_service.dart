import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_models.dart';

class TaskService {
  final String baseUrl = "https://todo-84dce-default-rtdb.asia-southeast1.firebasedatabase.app/tasks";

  Future<List<TaskModel>> fetchTasks() async {
    final res = await http.get(Uri.parse("$baseUrl.json"));

    if (res.statusCode != 200) {
      throw Exception("Failed to load tasks");
    }
    if (res.body == "null") {
      return [];
    }

    final Map<String, dynamic> data = jsonDecode(res.body);

    print(res.statusCode);
    print(res.body);

    List<TaskModel> tasks = [];
    data.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        tasks.add(TaskModel.fromJson(key, value));
      }
    });
    return tasks;
  }

  Future addTask(TaskModel task) async {

    await http.post(
      Uri.parse("$baseUrl.json"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(task.toJson()),
    );

  }

  Future updateTask(TaskModel task) async {
    final res = await http.patch(
        Uri.parse("$baseUrl/${task.id}.json"),
        body: jsonEncode(task.toJson())
    );
    if (res.statusCode != 200) {
      throw Exception("Failed to update task");
    }

  }

  Future deleteTask(String id) async {

    await http.delete(
        Uri.parse("$baseUrl/$id.json")
    );

  }

}