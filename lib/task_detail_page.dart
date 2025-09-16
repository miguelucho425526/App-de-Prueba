// lib/task_detail_page.dart
import 'package:flutter/material.dart';
import 'task_model.dart';
import 'fondo_widget.dart';

class TaskDetailPage extends StatelessWidget {
  final Task task;
  const TaskDetailPage({Key? key, required this.task}): super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle de tarea"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FondoWidget(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Título: ${task.title}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("Fecha límite: ${task.deadline}"),
              const SizedBox(height: 10),
              Text("Prioridad: ${task.priority}"),
              const SizedBox(height: 10),
              Text("Estado: ${task.completed ? "Completada" : "Pendiente"}"),
            ],
          ),
        ),
      ),
    );
  }
}
