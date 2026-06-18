import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'resource_page.dart';
import 'teacher_announcement_page.dart';
import 'teacher_attendance_page.dart';
import 'teacher_assignment_page.dart';
import 'teacher_result_page.dart';

class ClassroomDashboard extends StatelessWidget {
  final int classroomId;
  final String classroomName;

  const ClassroomDashboard({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  // স্টুডেন্ট লিস্ট দেখানোর ফিক্সড ফাংশন
  void _showJoinedStudents(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          // আপনার ডাটাবেস অনুযায়ী কলামের নাম 'name' এবং 'class_roll'
          future: Supabase.instance.client
              .from('student_classroom')
              .select('name, class_roll')
              .eq('classroom_id', classroomId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.greenAccent),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  "Error: ${snapshot.error}",
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            final students = snapshot.data ?? [];

            if (students.isEmpty) {
              return const Center(
                child: Text(
                  "No students joined yet.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    "Joined Students",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(color: Colors.white12),
                Expanded(
                  child: ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.blueAccent,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          students[index]['name'] ?? "No Name",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          "Roll: ${students[index]['class_roll'] ?? 'N/A'}",
                          style: const TextStyle(color: Colors.white60),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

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
        actions: [
          // ৩-ডট মেনু অপশন
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: const Color(0xFF1E1E1E),
            onSelected: (value) {
              if (value == 'students') _showJoinedStudents(context);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'students',
                child: Row(
                  children: [
                    Icon(
                      Icons.people_alt_rounded,
                      color: Colors.greenAccent,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Text(
                      "Joined Students",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ১. Latest Notice (Real-time)
            _buildLatestNotice(context),
            const SizedBox(height: 25),

            // ২. Resources ও Assignments
            Row(
              children: [
                Expanded(
                  child: _buildGridFolder(
                    context,
                    Icons.folder_copy_rounded,
                    "Resources",
                    Colors.blueAccent,
                    ResourcePage(classroomId: classroomId.toString()),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildGridFolder(
                    context,
                    Icons.task_rounded,
                    "Assignments",
                    Colors.greenAccent,
                    TeacherAssignmentPage(
                      classroomId: classroomId,
                      classroomName: classroomName,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // ৩. Result
            _buildLongFolder(
              context,
              Icons.analytics_rounded,
              "Result",
              Colors.pinkAccent,
              TeacherResultPage(classroomId: classroomId),
            ),
            const SizedBox(height: 15),

            // ৪. Attendance
            _buildLongFolder(
              context,
              Icons.check_circle_rounded,
              "Attendance",
              Colors.purpleAccent,
              TeacherAttendancePage(classroomId: classroomId),
            ),
          ],
        ),
      ),
    );
  }

  // Real-time Latest Notice Widget (অপরিবর্তিত)
  Widget _buildLatestNotice(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client
          .from('announcements')
          .stream(primaryKey: ['id'])
          .eq('classroom_id', classroomId)
          .order('created_at', ascending: false),
      builder: (context, snapshot) {
        String noticeText = "No announcements yet.";
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          noticeText = snapshot.data![0]['content'];
        }

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TeacherAnnouncementPage(
                classroomId: classroomId,
                classroomName: classroomName,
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
                const Text(
                  "Latest Notice",
                  style: TextStyle(
                    color: Colors.orangeAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  noticeText,
                  style: const TextStyle(color: Colors.white70),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Grid Folder Style (অপরিবর্তিত)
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

  // Long Folder Style (অপরিবর্তিত)
  Widget _buildLongFolder(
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(width: 15),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white30,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
