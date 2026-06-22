import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class StudentAnnouncementPage extends StatefulWidget {
  final int classroomId;
  final String classroomName;

  const StudentAnnouncementPage({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  @override
  State<StudentAnnouncementPage> createState() =>
      _StudentAnnouncementPageState();
}

class _StudentAnnouncementPageState extends State<StudentAnnouncementPage> {
  final _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          children: [
            Text(
              widget.classroomName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              "Notice",
              style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _supabase
            .from('announcements')
            .stream(primaryKey: ['id'])
            .eq('classroom_id', widget.classroomId)
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orangeAccent),
            );
          }
          final data = snapshot.data!;

          if (data.isEmpty) {
            return const Center(
              child: Text(
                "No notices yet",
                style: TextStyle(color: Colors.white38),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shrinkWrap: true, // এটি যুক্ত করা হয়েছে
            itemCount: data.length,
            itemBuilder: (context, i) {
              final item = data[i];
              final content = item['content'] ?? "";

              // কন্টেন্ট খালি থাকলে সেটি রেন্ডার হবে না
              if (content.isEmpty) return const SizedBox.shrink();

              final createdAt = item['created_at'] != null
                  ? DateTime.parse(item['created_at'])
                  : DateTime.now();

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E26),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        DateFormat('h:mm a, MMM d').format(createdAt),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 10,
                        ),
                      ),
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
