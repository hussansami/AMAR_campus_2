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
  bool _isSaving = false;

  // ✅ CACHE (MAIN FIX)
  List<Map<String, dynamic>> _tasks = [];

  Future<void> _saveTask() async {
    final user = _supabase.auth.currentUser;

    if (_isSaving) return;

    if (user == null ||
        _taskController.text.trim().isEmpty ||
        _selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Title and Date required!")));
      return;
    }

    setState(() => _isSaving = true);

    final taskTitle = _taskController.text.trim();
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);

    try {
      await _supabase.from('todos').insert({
        'user_id': user.id,
        'title': taskTitle,
        'due_date': dateStr,
        'is_done': false,
      });

      _taskController.clear();
      setState(() => _selectedDate = null);
    } catch (e) {
      debugPrint("Error saving task: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _supabase.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: Column(
        children: [
          // INPUT SECTION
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
                          hintStyle: TextStyle(color: Colors.white38),
                        ),
                      ),
                    ),

                    IconButton(
                      icon: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.blueAccent,
                              ),
                            )
                          : const Icon(
                              Icons.add_circle,
                              color: Colors.blueAccent,
                              size: 30,
                            ),
                      onPressed: _isSaving ? null : _saveTask,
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

                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                    }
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

          const Divider(color: Colors.white12),

          // LIST SECTION (FIXED STREAM + CACHE)
          Expanded(
            child: userId == null
                ? const Center(
                    child: Text(
                      "Please Login",
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _supabase
                        .from('todos')
                        .stream(primaryKey: ['id'])
                        .eq('user_id', userId)
                        .order('created_at', ascending: false),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      // ✅ STEP 1: remove duplicates safely
                      final Map<dynamic, Map<String, dynamic>> map = {};

                      for (final item in snapshot.data!) {
                        map[item['id']] = item;
                      }

                      // ✅ STEP 2: update cache
                      _tasks = map.values.toList();

                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];

                          return Dismissible(
                            key: ValueKey(task['id']),
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            confirmDismiss: (direction) async {
                              final confirmed = await showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text("Delete Task"),
                                  content: const Text("Confirm delete?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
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

                              if (confirmed == true) {
                                await _supabase
                                    .from('todos')
                                    .delete()
                                    .eq('id', task['id']);
                                return true;
                              }
                              return false;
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
                                  task['title'] ?? "",
                                  style: const TextStyle(color: Colors.white),
                                ),
                                subtitle: Text(
                                  "Due: ${task['due_date'] ?? ""}",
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
                                            if (mounted) {
                                              setState(
                                                () => _isUpdating = false,
                                              );
                                            }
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
