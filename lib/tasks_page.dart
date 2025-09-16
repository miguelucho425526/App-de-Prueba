// lib/tasks_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'task_model.dart';
import 'task_detail_page.dart';
import 'fondo_widget.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}): super(key: key);

  @override
  _TasksPageState createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString("tasks");
    if (tasksString != null) {
      setState(() {
        tasks = Task.decode(tasksString);
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("tasks", Task.encode(tasks));
  }

  void _addTask(String title, String deadline, String priority) {
    setState(() {
      tasks.add(Task(title: title, deadline: deadline, priority: priority));
    });
    _saveTasks();
  }

  void _removeTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
    _saveTasks();
  }

  void _toggleCompleted(int index) {
    setState(() {
      tasks[index].completed = !tasks[index].completed;
    });
    _saveTasks();
  }

  void _showAddTaskDialog() {
    TextEditingController titleController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String priority = "Media";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Nueva tarea"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleController, decoration: const InputDecoration(labelText: "Título")),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text("Fecha: ${selectedDate.toLocal()}".split(" ")[0]),
                      IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  DropdownButton<String>(
                    value: priority,
                    onChanged: (String? newValue) {
                      setDialogState(() {
                        priority = newValue!;
                      });
                    },
                    items: ["Alta", "Media", "Baja"].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
                TextButton(
                  onPressed: () {
                    _addTask(titleController.text, selectedDate.toString().split(" ")[0], priority);
                    Navigator.pop(context);
                  },
                  child: const Text("Agregar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // El Scaffold sigue aquí para manejar el FAB correctamente.
    return Scaffold(
      // Mantén el appBar `transparent` si quieres que el degradado se note debajo (opcional)
      backgroundColor: Colors.transparent,
      body: FondoWidget(
        child: tasks.isEmpty
            ? const Center(child: Text("No hay tareas aún"))
            : ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  return Dismissible(
                    key: Key(tasks[index].title + index.toString()),
                    background: Container(color: Colors.redAccent),
                    onDismissed: (direction) => _removeTask(index),
                    child: ListTile(
                      title: Text(tasks[index].title),
                      subtitle: Text("Vence: ${tasks[index].deadline} | Prioridad: ${tasks[index].priority}"),
                      trailing: Checkbox(
                        value: tasks[index].completed,
                        onChanged: (value) => _toggleCompleted(index),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TaskDetailPage(task: tasks[index])),
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
