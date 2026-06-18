import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:amar_campus/assignment_page.dart';

class TeacherAssignmentPage extends StatefulWidget {
  final int classroomId;
  final String classroomName;
  const TeacherAssignmentPage({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  @override
  State<TeacherAssignmentPage> createState() => _TeacherAssignmentPageState();
}

class _TeacherAssignmentPageState extends State<TeacherAssignmentPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _assignments = [];
  bool _isLoading = true;
  int _totalStudents = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final studentRes = await _supabase
          .from('student_classroom')
          .select('id')
          .eq('classroom_id', widget.classroomId);
      final assignmentRes = await _supabase
          .from('assignments')
          .select('*, student_submissions(id)')
          .eq('classroom_id', widget.classroomId)
          .order('id', ascending: false);

      if (mounted) {
        setState(() {
          _totalStudents = (studentRes as List).length;
          _assignments = List<Map<String, dynamic>>.from(assignmentRes);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteAssignment(int assignmentId, String title) async {
    try {
      await _supabase
          .from('student_submissions')
          .delete()
          .eq('assignment_id', assignmentId);
      await _supabase.from('assignments').delete().eq('id', assignmentId);
      _loadInitialData();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("'$title' has been deleted.")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  Future<void> _extendDueDate(int assignmentId, DateTime oldDate) async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: oldDate.isBefore(DateTime.now()) ? DateTime.now() : oldDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
    );

    if (newDate != null) {
      await _supabase
          .from('assignments')
          .update({'due_date': newDate.toIso8601String()})
          .eq('id', assignmentId);
      _loadInitialData();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Due date updated!")));
      }
    }
  }

  void _showThreeDotMenu(Map<String, dynamic> assignment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141622),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(
                Icons.date_range_rounded,
                color: Colors.blueAccent,
              ),
              title: const Text(
                "Extend Date",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _extendDueDate(
                  assignment['id'],
                  DateTime.parse(assignment['due_date']),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_sweep_rounded,
                color: Colors.redAccent,
              ),
              title: const Text(
                "Delete Assignment",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _deleteAssignment(assignment['id'], assignment['title']);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateTaskSheet() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 7));
    String? fileName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F111A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 30,
            top: 30,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Deploy New Task",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration("Assignment Title"),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: descController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration("Description..."),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setSheetState(() => selectedDate = picked);
                        }
                      },
                      icon: const Icon(
                        Icons.calendar_today,
                        color: Colors.purpleAccent,
                      ),
                      label: Text(
                        DateFormat('dd MMM').format(selectedDate),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        FilePickerResult? result = await FilePicker.platform
                            .pickFiles();
                        if (result != null) {
                          setSheetState(
                            () => fileName = result.files.single.name,
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.attach_file,
                        color: Colors.blueAccent,
                      ),
                      label: Text(
                        fileName ?? "Add File",
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty) return;
                    await _supabase.from('assignments').insert({
                      'classroom_id': widget.classroomId,
                      'title': titleController.text.trim(),
                      'task_description': descController.text.trim(),
                      'due_date': selectedDate.toIso8601String(),
                    });
                    Navigator.pop(context);
                    _loadInitialData();
                  },
                  child: const Text(
                    "CREATE ASSIGNMENT",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white30),
    filled: true,
    fillColor: Colors.white.withOpacity(0.04),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: 60,
              left: 15,
              right: 24,
              bottom: 15,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.classroomName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        "ASSIGNMENT MANAGEMENT",
                        style: TextStyle(
                          color: Colors.purpleAccent,
                          fontSize: 11,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.purpleAccent,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: _assignments.length,
                    itemBuilder: (context, i) {
                      final item = _assignments[i];
                      final subCount =
                          (item['student_submissions'] as List? ?? []).length;
                      String dueDate = item['due_date'] != null
                          ? DateFormat(
                              'dd MMM',
                            ).format(DateTime.parse(item['due_date']))
                          : 'N/A';

                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AssignmentPage(assignmentId: item['id']),
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.07),
                            ),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.purpleAccent.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.folder_copy_rounded,
                                    color: Colors.purpleAccent,
                                  ),
                                ),
                                title: Text(
                                  item['title'] ?? 'Untitled',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  "Due: $dueDate",
                                  style: const TextStyle(
                                    color: Colors.purpleAccent,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.more_vert_rounded,
                                    color: Colors.white54,
                                  ),
                                  onPressed: () => _showThreeDotMenu(item),
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.purpleAccent.withOpacity(0.05),
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(24),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "Submitted: $subCount | Remaining: ${_totalStudents - subCount < 0 ? 0 : _totalStudents - subCount}",
                                    style: const TextStyle(
                                      color: Colors.cyanAccent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _showCreateTaskSheet,
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text(
                  "CREATE TASK",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
