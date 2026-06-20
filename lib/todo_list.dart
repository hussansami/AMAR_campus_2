import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class TodoListWidget extends StatefulWidget {
  const TodoListWidget({super.key});

  @override
  State<TodoListWidget> createState() => _TodoListWidgetState();
}

class _TodoListWidgetState extends State<TodoListWidget> {
  final _supabase = Supabase.instance.client;
  final TextEditingController _taskController = TextEditingController();
  DateTime? _selectedDate;
  bool _isUpdating = false;

  Future<void> _saveTask() async {
    final user = _supabase.auth.currentUser;
    if (user == null || _taskController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Title and Date required!")));
      return;
    }

    await _supabase.from('todos').insert({
      'user_id': user.id,
      'title': _taskController.text.trim(),
      'due_date': DateFormat('yyyy-MM-dd').format(_selectedDate!),
      'is_done': false,
    });
    _taskController.clear();
    setState(() => _selectedDate = null);
  }

  @override
  Widget build(BuildContext context) {
    final userId = _supabase.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: Column(
        children: [
          // Input Section
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.blueAccent),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _taskController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Add Note...",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle,
                        color: Colors.blueAccent,
                        size: 30,
                      ),
                      onPressed: _saveTask,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: Colors.blueAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _selectedDate == null
                            ? "Select Date"
                            : "Due: ${DateFormat('dd MMM yyyy').format(_selectedDate!)}",
                        style: TextStyle(
                          color: _selectedDate == null
                              ? Colors.redAccent
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // List Section
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('todos')
                  .stream(primaryKey: ['id'])
                  .eq('user_id', userId!)
                  .order('created_at', ascending: false),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final tasks = snapshot.data!;

                return ListView.builder(
                  key: const PageStorageKey('todoList'),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Dismissible(
                      key: ValueKey(task['id']),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        return await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Delete Task"),
                            content: const Text("Confirm delete?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text("No"),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text(
                                  "Yes",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (direction) async {
                        await _supabase
                            .from('todos')
                            .delete()
                            .eq('id', task['id']);
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: (task['is_done'] == true)
                                ? Colors.green
                                : Colors.redAccent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(
                            task['title'],
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            "Due: ${task['due_date']}",
                            style: const TextStyle(color: Colors.grey),
                          ),
                          trailing: Checkbox(
                            value: task['is_done'] ?? false,
                            activeColor: Colors.green,
                            onChanged: _isUpdating
                                ? null
                                : (v) async {
                                    setState(() => _isUpdating = true);
                                    try {
                                      await _supabase
                                          .from('todos')
                                          .update({'is_done': v})
                                          .eq('id', task['id']);
                                    } catch (e) {
                                      debugPrint("Error: $e");
                                    } finally {
                                      if (mounted)
                                        setState(() => _isUpdating = false);
                                    }
                                  },
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
