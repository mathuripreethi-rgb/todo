class TaskModel {

  String? id;
  String title;
  bool completed;

  TaskModel({
    this.id,
    required this.title,
    this.completed = false
  });

  Map<String,dynamic> toJson(){
    return {
      "title": title,
      "completed": completed
    };
  }

  factory TaskModel.fromJson(String id, Map<String, dynamic> data){
    return TaskModel(
      id: id,
      title: data["title"] ?? "",
      completed: data["completed"] ?? false,
    );
  }
}