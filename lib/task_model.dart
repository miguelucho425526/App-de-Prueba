import 'dart:convert';

class Task {
  String title;
  String deadline;
  String priority;
  bool completed;

  Task({
    required this.title,
    required this.deadline,
    required this.priority,
    this.completed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "deadline": deadline,
      "priority": priority,
      "completed": completed,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      title: map["title"],
      deadline: map["deadline"],
      priority: map["priority"],
      completed: map["completed"],
    );
  }

  static String encode(List<Task> tasks) =>
      json.encode(tasks.map((t) => t.toMap()).toList());

  static List<Task> decode(String tasks) =>
      (json.decode(tasks) as List<dynamic>).map<Task>((item) => Task.fromMap(item)).toList();
}
