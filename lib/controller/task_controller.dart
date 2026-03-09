import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/task_models.dart';
import '../services/task_service.dart';

class TaskController extends GetxController {

  final TaskService service = TaskService();

  var tasks = <TaskModel>[].obs;
  var loading = false.obs;

  @override
  void onInit() {
    fetchTasks();
    super.onInit();
  }

  void fetchTasks() async {
    try{
      loading(true);
      tasks.value = await service.fetchTasks();
    } catch (e){
      Get.snackbar(
        "Error",
        "Failed to load tasks",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      print(e);
    }finally{
      loading(false);
    }
    // loading(true);
    // tasks.value = await service.fetchTasks();
    // loading(false);
  }

  void addTask(String title) async {
    await service.addTask(
        TaskModel(title: title)
    );
    fetchTasks();
  }

  void editTask(TaskModel task, String title) async {
    task.title = title;
    await service.updateTask(task);
    fetchTasks();
  }

  void toggleTask(TaskModel task) async {
    task.completed = !task.completed;
    await service.updateTask(task);
    fetchTasks();
  }

  void deleteTask(String id) async {
    await service.deleteTask(id);
    fetchTasks();
  }

}