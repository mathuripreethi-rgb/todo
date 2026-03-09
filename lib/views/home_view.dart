import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../controller/task_controller.dart';
import '../shimmer/home_tag_category_card_shimmer.dart';
import 'login_view.dart';

class HomeView extends StatelessWidget {
  final TaskController controller = Get.put(TaskController());
  final TextEditingController textController = TextEditingController();
  DateTime? currentBackPressTime;
  final GoogleSignIn googleSignIn = GoogleSignIn();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text("My Tasks"),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: InkWell(
                onTap: () async {
                  logoutUser();
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Color(0xFF2E7D32)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.white),
                        SizedBox(width: 6),
                        Text('Logout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600
                        ),)
                      ],
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
        body: Obx(() {
          if(controller.loading.value){
            return
              homeTaskShimmer();
              const Center(child: CircularProgressIndicator());
          }
          if(controller.tasks.isEmpty){
            return const Center(child: Text("No tasks yet"));
          }
          return RefreshIndicator(
            onRefresh: () async {
              controller.fetchTasks();
            },
            child: ListView.builder(
              itemCount: controller.tasks.length,
              itemBuilder: (context,index){
                final task = controller.tasks[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6
                  ),
                  child: ListTile(
                    title: Text(
                      capitalizeFirstLetter(task.title),
                      style: TextStyle(
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    leading: Checkbox(
                      fillColor: MaterialStateProperty.resolveWith((states) {
                        if (states.contains(MaterialState.selected)) {
                          return Colors.green;
                        }
                        return Colors.white;
                      }),
                      value: task.completed,
                      onChanged: (_){
                        controller.toggleTask(task);
                      },
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        IconButton(
                          icon: const Icon(Icons.edit,color: Colors.blue),
                          onPressed: (){
                            openAddTaskDialog(task);
                          },
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete,color: Colors.red),
                          onPressed: (){
                            controller.deleteTask(task.id!);
                          },
                        ),

                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
        floatingActionButton: FloatingActionButton(
          onPressed: () => openAddTaskDialog(null),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  String capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
  openAddTaskDialog(task) {
    if (task != null) {
      textController.text = task.title;
    } else {
      textController.clear();
    }
    Get.defaultDialog(
      titlePadding: EdgeInsets.only(top: 16),
      title: task == null ? "Add Task" : "Edit Task",
      titleStyle: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 18,
        color: Color(0xFF2E7D32)
      ),
      content: Column(
        children: [
          Divider(
            color: Colors.grey,
          ),
          Text(
            task == null ? "Add your Task" : "Edit your Task",
          style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16
          ),),
          SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextFormField(
              controller: textController,
              decoration: InputDecoration(
                hintText: 'Enter Task',
                filled: true,
                fillColor: Colors.grey.withOpacity(.1),
                // errorText: 'Please enter you email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2E7D32),
              ),
            onPressed: () {
              if(textController.text.trim().isEmpty){
                Get.snackbar("Error", "Enter a task");
                return;
              }
              if(task == null){
                controller.addTask(textController.text);
              } else {
                controller.editTask(task, textController.text);
              }
              textController.clear();
              Get.back();
            },
            child: const Text("Add Task",
            style: TextStyle(
              color: Colors.white
            ),),
          )
        ],
      ),
    );
  }

  Future<bool> onWillPop() {
    final DateTime now = DateTime.now();
    if (currentBackPressTime == null || now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      Get.snackbar(
        'Want to close app',
        "Press again to exit",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return Future.value(false);
    }
    return Future.value(true);
  }

  Future<void> logoutUser() async {
    try {
      await FirebaseAuth.instance.signOut();
      await googleSignIn.signOut();
      Get.offAll(const LoginView());
    } catch (e) {
      Get.snackbar(
        "Logout Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      print('Logout Error: ' + e.toString());
    }
  }

}