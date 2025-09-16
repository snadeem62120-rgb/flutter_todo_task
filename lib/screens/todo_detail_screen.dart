import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';

class TodoDetailScreen extends StatelessWidget {
  final Todo todo;

  const TodoDetailScreen({required this.todo, super.key});

  @override
  Widget build(BuildContext context) {
    final todoService = Provider.of<TodoService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(todo.todo),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              _showEditDialog(context, todo, todoService);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Task Details',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF424874), // Dark blue for heading
              ),
            ),
            const SizedBox(height: 20),
            _buildInfoRow(Icons.assignment, todo.todo),
            const SizedBox(height: 10),
            _buildStatusRow(todo),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                icon: Icon(todo.completed ? Icons.undo : Icons.check),
                label: Text(todo.completed ? 'Mark as Incomplete' : 'Mark as Completed'),
                onPressed: () {
                  final updatedTodo = Todo(
                    id: todo.id,
                    todo: todo.todo,
                    completed: !todo.completed,
                  );
                  todoService.updateTodo(updatedTodo);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: todo.completed ? Colors.orange : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF424874)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(Todo todo) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            todo.completed ? Icons.check_circle : Icons.watch_later,
            color: todo.completed ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 10),
          Text(
            'Status: ${todo.completed ? "Completed" : "Incomplete"}',
            style: const TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Todo todo, TodoService todoService) {
    final editController = TextEditingController(text: todo.todo);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(hintText: 'Edit task'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (editController.text.isNotEmpty) {
                  final updatedTodo = Todo(
                    id: todo.id,
                    todo: editController.text,
                    completed: todo.completed,
                  );
                  todoService.updateTodo(updatedTodo);
                  Navigator.pop(context); // Close the dialog
                  Navigator.pop(context); // Go back to the list screen
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}