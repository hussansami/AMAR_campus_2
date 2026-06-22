import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class AssignmentPage extends StatefulWidget {
  final int assignmentId;

  const AssignmentPage({super.key, required this.assignmentId});

  @override
  State<AssignmentPage> createState() => _AssignmentPageState();
}

class _AssignmentPageState extends State<AssignmentPage> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? assignmentData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAssignmentDetails();
  }

  Future<void> _fetchAssignmentDetails() async {
    try {
      final res = await supabase
          .from('assignments')
          .select('title, task_description, classroom_id')
          .eq('id', widget.assignmentId)
          .single();
      if (mounted) {
        setState(() {
          assignmentData = res;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching assignment: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading)
      return const Scaffold(
        backgroundColor: Color(0xFF0F111A),
        body: Center(
          child: CircularProgressIndicator(color: Colors.cyanAccent),
        ),
      );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F111A),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            assignmentData?['title'] ?? "Assignment",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Column(
          children: [
            _buildDescriptionBox(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TabBar(
                indicatorColor: Colors.cyanAccent,
                labelColor: Colors.cyanAccent,
                unselectedLabelColor: Colors.white54,
                tabs: const [
                  Tab(text: "Submitted"),
                  Tab(text: "Pending"),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [_buildSubmittedList(), _buildPendingList()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionBox() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Description",
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.cyanAccent),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            assignmentData?['task_description'] ?? "No description.",
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmittedList() {
    final cId = assignmentData?['classroom_id'];

    return StreamBuilder(
      stream: supabase
          .from('student_submissions')
          .stream(primaryKey: ['id'])
          .eq('assignment_id', widget.assignmentId),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(
            child: CircularProgressIndicator(color: Colors.cyanAccent),
          );
        final data = snapshot.data as List;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (context, i) {
            final sub = data[i];
            return FutureBuilder(
              // ✅ classroom_id দিয়েও filter করছি যাতে সঠিক student এর name/roll আসে
              future: supabase
                  .from('student_classroom')
                  .select('name, class_roll')
                  .eq('student_id', sub['student_id'])
                  .eq('classroom_id', cId)
                  .maybeSingle(),
              builder: (context, stRes) {
                final String name = (stRes.hasData && stRes.data != null)
                    ? stRes.data!['name'].toString()
                    : "Unknown";
                final String roll = (stRes.hasData && stRes.data != null)
                    ? stRes.data!['class_roll'].toString()
                    : "--";
                final String comment =
                    (sub['comment'] != null &&
                        sub['comment'].toString().isNotEmpty)
                    ? sub['comment']
                    : "No comment";

                String dateStr = "--";
                if (sub['created_at'] != null) {
                  try {
                    dateStr = DateFormat(
                      'dd MMM, hh:mm a',
                    ).format(DateTime.parse(sub['created_at']));
                  } catch (e) {
                    dateStr = "--";
                  }
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.cyanAccent.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          roll,
                          style: const TextStyle(
                            color: Colors.cyanAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Comment: $comment",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            dateStr,
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 10,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.download,
                              color: Colors.cyanAccent,
                            ),
                            onPressed: () async {
                              if (sub['file_url'] != null)
                                await launchUrl(Uri.parse(sub['file_url']));
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildPendingList() {
    return FutureBuilder(
      future: _getPendingStudents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(
            child: CircularProgressIndicator(color: Colors.cyanAccent),
          );
        final list = snapshot.data as List? ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final student = list[i];
            final String name = student['name']?.toString() ?? "Unknown";
            final String roll = student['class_roll']?.toString() ?? "--";

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.white12,
                  child: Text(
                    roll,
                    style: const TextStyle(color: Colors.cyanAccent),
                  ),
                ),
                title: Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Text(
                  "Pending",
                  style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<List> _getPendingStudents() async {
    final cId = assignmentData?['classroom_id'];
    if (cId == null) return [];
    final all = await supabase
        .from('student_classroom')
        .select('student_id, name, class_roll')
        .eq('classroom_id', cId);
    final sub = await supabase
        .from('student_submissions')
        .select('student_id')
        .eq('assignment_id', widget.assignmentId);
    List subIds = sub.map((e) => e['student_id']).toList();
    return all.where((s) => !subIds.contains(s['student_id'])).toList();
  }
}
