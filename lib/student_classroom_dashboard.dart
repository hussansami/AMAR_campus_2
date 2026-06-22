import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'student_resource_page.dart';
import 'student_announcement_page.dart';
import 'student_assignment_page.dart';

class StudentClassroomDashboard extends StatefulWidget {
  final int classroomId;
  final String classroomName;

  const StudentClassroomDashboard({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  @override
  State<StudentClassroomDashboard> createState() =>
      _StudentClassroomDashboardState();
}

class _StudentClassroomDashboardState extends State<StudentClassroomDashboard> {
  String _selectedView = "Dashboard";
  List<Map<String, dynamic>> _results = [];
  List<Map<String, dynamic>> _attendanceHistory = [];
  double _attendancePercentage = 0.0;
  bool _isLoading = false;

  Future<void> _fetchResults() async {
    setState(() => _isLoading = true);
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final data = await Supabase.instance.client
            .from('student_marks')
            .select('marks, exam!inner(exam_name, classroom_id)')
            .eq('student_id', user.id)
            .eq('exam.classroom_id', widget.classroomId);

        if (mounted) {
          setState(() => _results = List<Map<String, dynamic>>.from(data));
        }
      } catch (e) {
        debugPrint("Error fetching results: $e");
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _fetchAttendance() async {
    setState(() => _isLoading = true);
    final user = Supabase.instance.client.auth.currentUser;

    if (user != null) {
      try {
        // .single() এর বদলে .maybeSingle() ব্যবহার করা হয়েছে যাতে ক্র্যাশ না করে
        final studentClassData = await Supabase.instance.client
            .from('student_classroom')
            .select('id')
            .eq('student_id', user.id)
            .eq('classroom_id', widget.classroomId)
            .maybeSingle();

        if (studentClassData != null) {
          final int myStudentId = studentClassData['id'];

          final data = await Supabase.instance.client
              .from('attendance')
              .select('date, status')
              .eq('classroom_id', widget.classroomId)
              .eq('student_id', myStudentId)
              .order('date', ascending: false);

          if (mounted) {
            int presentCount = 0;
            for (var item in data) {
              if (item['status'] == 'Present') presentCount++;
            }
            setState(() {
              _attendanceHistory = List<Map<String, dynamic>>.from(data);
              _attendancePercentage = data.isNotEmpty
                  ? (presentCount / data.length) * 100
                  : 0.0;
            });
          }
        }
      } catch (e) {
        debugPrint("Error fetching attendance: $e");
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: Text(
          widget.classroomName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildLatestNotice(context),
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: _buildGridFolder(
                    context,
                    Icons.folder_copy_rounded,
                    "Resources",
                    Colors.blueAccent,
                    StudentResourcePage(
                      classroomId: widget.classroomId,
                      classroomName: widget.classroomName,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildGridFolder(
                    context,
                    Icons.task_rounded,
                    "Assignments",
                    Colors.greenAccent,
                    StudentAssignmentPage(classroomId: widget.classroomId),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    Icons.check_circle_rounded,
                    "Attendance",
                    Colors.purpleAccent,
                    () {
                      setState(() => _selectedView = "Attendance");
                      _fetchAttendance();
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildActionButton(
                    Icons.analytics_rounded,
                    "Result",
                    Colors.pinkAccent,
                    () {
                      setState(() => _selectedView = "Result");
                      _fetchResults();
                    },
                  ),
                ),
              ],
            ),
            if (_selectedView != "Dashboard") ...[
              const SizedBox(height: 25),
              _selectedView == "Result"
                  ? _buildResultView()
                  : _buildAttendanceView(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceView() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
      ),
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.purpleAccent),
            )
          : Column(
              children: [
                Text(
                  "Attendance: ${_attendancePercentage.toStringAsFixed(1)}%",
                  style: const TextStyle(
                    color: Colors.purpleAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _attendanceHistory.isEmpty
                    ? const Text(
                        "No records found.",
                        style: TextStyle(color: Colors.white54),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _attendanceHistory.length,
                        separatorBuilder: (ctx, i) =>
                            const Divider(color: Colors.white10),
                        itemBuilder: (ctx, i) => ListTile(
                          title: Text(
                            (_attendanceHistory[i]['date'] ?? "").toString(),
                            style: const TextStyle(color: Colors.white),
                          ),
                          trailing: Text(
                            (_attendanceHistory[i]['status'] ?? "").toString(),
                            style: TextStyle(
                              color:
                                  _attendanceHistory[i]['status'] == 'Present'
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
    );
  }

  Widget _buildResultView() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.pinkAccent.withOpacity(0.3)),
      ),
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.pinkAccent),
            )
          : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _results.length,
              itemBuilder: (ctx, i) => ListTile(
                title: Text(
                  (_results[i]['exam']?['exam_name'] ?? 'Unknown').toString(),
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: Text(
                  "${_results[i]['marks'] ?? 0}",
                  style: const TextStyle(
                    color: Colors.pinkAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: _selectedView == title
              ? color.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: _selectedView == title
                ? color
                : Colors.white.withOpacity(0.05),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLatestNotice(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client
          .from('announcements')
          .stream(primaryKey: ['id'])
          .eq('classroom_id', widget.classroomId)
          .order('created_at', ascending: false)
          .limit(1),
      builder: (context, snapshot) {
        String noticeText = "No announcements yet.";
        String dateText = "";
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          noticeText = (snapshot.data![0]['content'] ?? "").toString();
          if (snapshot.data![0]['created_at'] != null) {
            DateTime date = DateTime.parse(snapshot.data![0]['created_at']);
            dateText = DateFormat('MMM d, h:mm a').format(date);
          }
        }
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StudentAnnouncementPage(
                classroomId: widget.classroomId,
                classroomName: widget.classroomName,
              ),
            ),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orangeAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orangeAccent.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.campaign_rounded, color: Colors.orangeAccent),
                    SizedBox(width: 8),
                    Text(
                      "Latest Notice",
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  noticeText,
                  style: const TextStyle(color: Colors.white70),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (dateText.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    dateText,
                    style: const TextStyle(color: Colors.white30, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridFolder(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    Widget next,
  ) {
    return GestureDetector(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => next)),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
