import 'package:flutter/material.dart';

class TodoListWidget extends StatefulWidget {
  const TodoListWidget({super.key});

  @override
  State<TodoListWidget> createState() => _TodoListWidgetState();
}

class _TodoListWidgetState extends State<TodoListWidget> {
  final List<Map<String, dynamic>> _todoItems = [
    {'task': 'Complete Software Eng Assignment', 'isDone': false},
    {'task': 'Review Networking Subnetting Lab', 'isDone': true},
  ];
  final TextEditingController _taskController = TextEditingController();

  void _addTodoItem(String task) {
    if (task.isNotEmpty) {
      setState(() {
        _todoItems.add({'task': task, 'isDone': false});
      });
      _taskController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff111827),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '✅ Task Board',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _taskController,
                  decoration: const InputDecoration(
                    hintText: 'Add campus task...',
                    border: InputBorder.none,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_box_rounded,
                  color: Color(0xff6366f1),
                ),
                onPressed: () => _addTodoItem(_taskController.text),
              ),
            ],
          ),
          const Divider(color: Colors.white10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _todoItems.length,
            itemBuilder: (context, index) {
              return CheckboxListTile(
                title: Text(
                  _todoItems[index]['task'],
                  style: TextStyle(
                    decoration: _todoItems[index]['isDone']
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                value: _todoItems[index]['isDone'],
                activeColor: const Color(0xff6366f1),
                onChanged: (val) {
                  setState(() {
                    _todoItems[index]['isDone'] = val;
                  });
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
