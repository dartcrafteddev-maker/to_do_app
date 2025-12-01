import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/providers/task_provider.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final TextEditingController _taskController = TextEditingController();

  void _showAddTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add New Task'),
        content: TextField(
          controller: _taskController,
          decoration: InputDecoration(hintText: 'Enter Task Title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (_taskController.text.isNotEmpty) {
                Provider.of<TaskProvider>(
                  context,
                  listen: false,
                ).addTask(Task(title: _taskController.text));
                _taskController.clear();
                Navigator.pop(context);
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('To Do App')),
      body: Consumer<TaskProvider>(
        builder: (context, TaskProvider, _) {
          if (TaskProvider.tasks.isEmpty) {
            return Center(child: Text('No Tasks Yet!'));
          }
          return ListView.builder(
            itemCount: TaskProvider.tasks.length,
            itemBuilder: (_, index) {
              final task = TaskProvider.tasks[index];
              return ListTile(
                title: Text(
                  task.title,
                  style: TextStyle(
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                leading: Checkbox(
                  value: task.isDone,
                  onChanged: (value) {
                    task.isDone = value!;
                    TaskProvider.saveTask(task);
                  },
                ),
                trailing: IconButton(
                  onPressed: () => TaskProvider.deleteTask(task),
                  icon: Icon(Icons.delete, color: Colors.red),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: Icon(Icons.add),
      ),
    );
  }
}
