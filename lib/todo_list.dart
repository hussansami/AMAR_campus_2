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
        color: Colors.white, // Background set to White
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '✅ Task Board',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _taskController,
                  style: const TextStyle(color: Colors.black87),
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
          const Divider(color: Colors.black12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _todoItems.length,
            itemBuilder: (context, index) {
              return CheckboxListTile(
                title: Text(
                  _todoItems[index]['task'],
                  style: TextStyle(
                    color: Colors.black87,
                    decoration: _todoItems[index]['isDone']
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                value: _todoItems[index]['isDone'],
                activeColor: const Color(0xff6366f1),
                checkColor: Colors.white,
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
