import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'assignment_submission_page.dart';

class StudentAssignmentPage extends StatefulWidget {
  final int classroomId;
  final String classroomName;
  const StudentAssignmentPage({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  @override
  State<StudentAssignmentPage> createState() => _StudentAssignmentPageState();
}

class _StudentAssignmentPageState extends State<StudentAssignmentPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _assignments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStudentTasks();
  }

  Future<void> _fetchStudentTasks() async {
    try {
      final data = await _supabase
          .from('assignments')
          .select('*')
          .eq('classroom_id', widget.classroomId)
          .order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          _assignments = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _calculateTimeRemaining(String dueDateStr) {
    DateTime due = DateTime.parse(dueDateStr);
    Duration diff = due.difference(DateTime.now());
    if (diff.isNegative) return "Time Over";
    if (diff.inDays > 0) return "${diff.inDays} days left";
    if (diff.inHours > 0) return "${diff.inHours} hours left";
    return "${diff.inMinutes} mins left";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: 60,
              left: 20,
              right: 20,
              bottom: 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.classroomName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.3),
                    ),
                  ),
                  child: const Text(
                    "Student Assignment Board",
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.greenAccent),
                  )
                : _assignments.isEmpty
                ? const Center(
                    child: Text(
                      "No assignments here.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    itemCount: _assignments.length,
                    itemBuilder: (context, index) {
                      final assign = _assignments[index];
                      String timeLeft = _calculateTimeRemaining(
                        assign['due_date'],
                      );
                      bool isOver = timeLeft == "Time Over";

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.02),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isOver
                                ? Colors.redAccent.withOpacity(0.2)
                                : Colors.greenAccent.withOpacity(0.15),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Icon(
                            Icons.folder_open_rounded,
                            color: isOver
                                ? Colors.redAccent
                                : Colors.greenAccent,
                            size: 32,
                          ),
                          title: Text(
                            assign['title'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              "Last Date: ${assign['due_date'].toString().substring(0, 16)}",
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          trailing: Text(
                            timeLeft,
                            style: TextStyle(
                              color: isOver
                                  ? Colors.redAccent
                                  : Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AssignmentSubmissionPage(assignment: assign),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
