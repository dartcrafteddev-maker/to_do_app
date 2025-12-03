import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/providers/task_provider.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final TextEditingController _taskController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    String searchText = "";

    return Scaffold(
      appBar: AppBar(title: const Text('To Do App')),

      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, _) {
          final filteredTasks = taskProvider.tasks
              .where(
                (task) =>
                    task.title.toLowerCase().contains(searchText.toLowerCase()),
              )
              .toList();

          return StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        hintText: "Search tasks...",
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchText = value;
                        });
                      },
                    ),
                  ),

                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredTasks.length,
                      itemBuilder: (_, index) {
                        final task = filteredTasks[index];

                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            border: task.priority == "High"
                                ? Border.all(color: Colors.red, width: 2)
                                : Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            title: Text(
                              "${task.title}  (${task.priority})",
                              style: TextStyle(
                                fontWeight: task.priority == "High"
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                decoration: task.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text("Category: ${task.category}"),

                            leading: Checkbox(
                              value: task.isDone,
                              onChanged: (value) {
                                task.isDone = value!;
                                taskProvider.saveTask(task);
                              },
                            ),

                            trailing: IconButton(
                              onPressed: () => taskProvider.deleteTask(task),
                              icon: const Icon(Icons.delete, color: Colors.red),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        String selectedcategory = 'General';
        String selectedPriority = 'Medium';

        return AlertDialog(
          title: const Text('Add New Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _taskController,
                decoration: const InputDecoration(hintText: 'Enter Task Title'),
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: selectedcategory,
                items: ["General", "Office", "Shopping", "Learning"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => selectedcategory = val!,
                decoration: const InputDecoration(labelText: 'Category'),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: selectedPriority,
                items: ["High", "Medium", "Low"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => selectedPriority = val!,
                decoration: const InputDecoration(labelText: "Priority"),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (_taskController.text.isNotEmpty) {
                  Provider.of<TaskProvider>(context, listen: false).addTask(
                    Task(
                      title: _taskController.text,
                      category: selectedcategory,
                      priority: selectedPriority,
                    ),
                  );

                  _taskController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}
