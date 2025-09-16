import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/todo_service.dart';
import '../models/todo.dart';
import 'todo_detail_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final todoService = Provider.of<TodoService>(context, listen: false);
      await todoService.fetchTodos();
      if (todoService.todos.isNotEmpty) {
        for (int i = 0; i < todoService.todos.length; i++) {
          _listKey.currentState?.insertItem(i, duration: const Duration(milliseconds: 500));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-Do List'),
      ),
      body: Consumer<TodoService>(
        builder: (context, todoService, child) {
          if (todoService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (todoService.todos.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No tasks yet!',
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                  Text(
                    'Add a new task using the + button.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return AnimatedList(
            key: _listKey,
            initialItemCount: todoService.todos.length,
            itemBuilder: (context, index, animation) {
              final todo = todoService.todos[index];
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(-1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: Card(
                  color: Colors.white, // Card background
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    title: Text(
                      todo.todo,
                      style: TextStyle(
                        decoration: todo.completed ? TextDecoration.lineThrough : null,
                        color: todo.completed ? Colors.grey : Colors.black,
                        fontSize: 16,
                        fontWeight: todo.completed ? FontWeight.normal : FontWeight.bold,
                      ),
                    ),
                    leading: Checkbox(
                      value: todo.completed,
                      onChanged: (bool? value) {
                        final updatedTodo = Todo(
                          id: todo.id,
                          todo: todo.todo,
                          completed: value!,
                        );
                        todoService.updateTodo(updatedTodo);
                      },
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        final removedItem = todoService.todos[index];
                        todoService.deleteTodo(removedItem.id);
                        _listKey.currentState?.removeItem(
                          index,
                          (context, animation) => SlideTransition(
                            position: Tween<Offset>(
                              begin: Offset.zero,
                              end: const Offset(1, 0),
                            ).animate(animation),
                            child: Card(
                              child: ListTile(title: Text(removedItem.todo)),
                            ),
                          ),
                        );
                      },
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TodoDetailScreen(todo: todo),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              final newTodoController = TextEditingController();
              return AlertDialog(
                title: const Text('Add New Task'),
                content: TextField(
                  controller: newTodoController,
                  decoration: const InputDecoration(hintText: 'Enter task'),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      if (newTodoController.text.isNotEmpty) {
                        final newTodo = Todo(
                          id: DateTime.now().millisecondsSinceEpoch,
                          todo: newTodoController.text,
                          completed: false,
                        );
                        final initialLength = Provider.of<TodoService>(context, listen: false).todos.length;
                        Provider.of<TodoService>(context, listen: false).addTodo(newTodo);
                        _listKey.currentState?.insertItem(initialLength, duration: const Duration(milliseconds: 500));
                      }
                      Navigator.pop(context);
                    },
                    child: const Text('Add'),
                  ),
                ],
              );
            },
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}