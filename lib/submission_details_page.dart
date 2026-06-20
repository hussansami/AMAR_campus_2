import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AssignmentSubmissionPage extends StatefulWidget {
  final int assignmentId;
  final int classroomId;

  const AssignmentSubmissionPage({
    super.key,
    required this.assignmentId,
    required this.classroomId,
  });

  @override
  State<AssignmentSubmissionPage> createState() =>
      _AssignmentSubmissionPageState();
}

class _AssignmentSubmissionPageState extends State<AssignmentSubmissionPage> {
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F111A),
        appBar: AppBar(
          title: const Text(
            "Assignment Details",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Submitted"),
              Tab(text: "Pending"),
            ],
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.blueAccent,
          ),
        ),
        body: Column(
          children: [
            // --- ১. বড় ডেসক্রিপশন বক্স (Fetch from assignments table) ---
            FutureBuilder(
              future: supabase
                  .from('assignments')
                  .select('task_description')
                  .eq('id', widget.assignmentId)
                  .single(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoadingBox();
                }
                final description =
                    snapshot.data?['task_description'] ??
                    "No description available.";
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Assignment Description",
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // --- ২. ট্যাব ভিউ (Submitted & Pending) ---
            Expanded(
              child: TabBarView(
                children: [_buildSubmittedTab(), _buildPendingTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // লোডিং অবস্থার জন্য ছোট উইজেট
  Widget _buildLoadingBox() {
    return Container(
      height: 100,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  // --- SUBMITTED TAB LOGIC ---
  Widget _buildSubmittedTab() {
    return StreamBuilder(
      // এখানে student_submissions এর সাথে student_classroom জয়েন করা হয়েছে নাম ও রোলের জন্য
      stream: supabase
          .from('student_submissions')
          .stream(primaryKey: ['id'])
          .eq('assignment_id', widget.assignmentId),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final submissions = snapshot.data as List;

        if (submissions.isEmpty) {
          return const Center(
            child: Text(
              "No one submitted yet.",
              style: TextStyle(color: Colors.white38),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: submissions.length,
          itemBuilder: (context, index) {
            final sub = submissions[index];
            return FutureBuilder(
              // প্রতিটা সাবমিশনের স্টুডেন্ট আইডি দিয়ে নাম ও রোল আনা
              future: supabase
                  .from('student_classroom')
                  .select('name, class_roll')
                  .eq('student_id', sub['student_id'])
                  .single(),
              builder: (context, stSnapshot) {
                final name = stSnapshot.data?['name'] ?? "Loading...";
                final roll = stSnapshot.data?['class_roll'] ?? "";

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            "Roll: $roll",
                            style: const TextStyle(color: Colors.blueAccent),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 20),
                      Text(
                        "Comment: ${sub['comment'] ?? 'No comment'}",
                        style: const TextStyle(color: Colors.white60),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            /* ফাইল ওপেন করার লজিক */
                          },
                          icon: const Icon(Icons.file_present),
                          label: const Text("View Submitted File"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent.withOpacity(0.2),
                          ),
                        ),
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

  // --- PENDING TAB LOGIC ---
  Widget _buildPendingTab() {
    return FutureBuilder(
      // ১. ক্লাসরুমের সব স্টুডেন্ট আনা
      // ২. সাবমিশন টেবিল থেকে ওই অ্যাসাইনমেন্টের স্টুডেন্টদের বাদ দেওয়া
      future: _getPendingStudents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final pendingList = snapshot.data as List? ?? [];

        if (pendingList.isEmpty) {
          return const Center(
            child: Text(
              "No pending students.",
              style: TextStyle(color: Colors.greenAccent),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pendingList.length,
          itemBuilder: (context, index) {
            final student = pendingList[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              leading: CircleAvatar(
                backgroundColor: Colors.blueAccent.withOpacity(0.1),
                child: Text(
                  student['class_roll'].toString(),
                  style: const TextStyle(color: Colors.blueAccent),
                ),
              ),
              title: Text(
                student['name'],
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                "Not submitted yet",
                style: TextStyle(
                  color: Colors.redOpacity,
                  fontSize: 12,
                  color: Colors.orangeAccent,
                ),
              ),
            );
          },
        );
      },
    );
  }

  // পেন্ডিং স্টুডেন্ট বের করার ফাংশন
  Future<List> _getPendingStudents() async {
    // এই ক্লাসের সব স্টুডেন্ট
    final allStudents = await supabase
        .from('student_classroom')
        .select('student_id, name, class_roll')
        .eq('classroom_id', widget.classroomId);

    // যারা অলরেডি সাবমিট করেছে
    final submittedData = await supabase
        .from('student_submissions')
        .select('student_id')
        .eq('assignment_id', widget.assignmentId);

    List submittedIds = submittedData.map((e) => e['student_id']).toList();

    // ফিল্টার: যারা সাবমিট করেনি শুধু তাদের রাখা
    return allStudents
        .where((student) => !submittedIds.contains(student['student_id']))
        .toList();
  }
}
