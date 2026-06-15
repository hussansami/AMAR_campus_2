import 'package:flutter/material.dart';
import 'resource_page.dart';
import 'announcement_page.dart';
import 'attendance_result_page.dart';
import 'joined_students_page.dart';
import 'teacher_assignment_page.dart'; // আপনার নতুন পেজ

class ClassroomDashboard extends StatelessWidget {
  final int classroomId;
  final String classroomName;

  const ClassroomDashboard({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: Text(
          classroomName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: const Color(0xFF1E1E1E),
            onSelected: (value) {
              if (value == 'students') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        JoinedStudentsPage(classroomId: classroomId.toString()),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'students',
                child: Text(
                  "Joined Students",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            _buildCard(
              context,
              Icons.folder_copy_rounded,
              "Resources",
              Colors.blueAccent,
              ResourcePage(classroomId: classroomId.toString()),
            ),
            _buildCard(
              context,
              Icons.campaign_rounded,
              "Announcements",
              Colors.orangeAccent,
              const AnnouncementPage(),
            ),
            _buildCard(
              context,
              Icons.task_rounded,
              "Assignments",
              Colors.greenAccent,
              TeacherAssignmentPage(
                classroomId: classroomId,
                classroomName: classroomName,
              ),
            ),
            _buildCard(
              context,
              Icons.analytics_rounded,
              "Attendance & Result",
              Colors.purpleAccent,
              const AttendanceResultPage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    Widget page,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => page),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 45, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
