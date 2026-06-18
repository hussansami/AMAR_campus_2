import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AssignmentSubmissionPage extends StatelessWidget {
  final int assignmentId;
  const AssignmentSubmissionPage({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: const Text("Submissions", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder(
        stream: Supabase.instance.client
            .from('student_submissions')
            .stream(primaryKey: ['id'])
            .eq('assignment_id', assignmentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
            return const Center(
              child: Text(
                "No submissions yet.",
                style: TextStyle(color: Colors.white38),
              ),
            );
          }

          final submissions = snapshot.data as List;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: submissions.length,
            itemBuilder: (context, i) {
              final sub = submissions[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Student ID: ${sub['student_id']}",
                      style: const TextStyle(color: Colors.blueAccent),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Comment: ${sub['comment'] ?? 'No comment provided'}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        /* ফাইল খোলার জন্য URL ব্যবহার করুন: sub['file_url'] */
                      },
                      child: const Text("View File"),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
