import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentResultPage extends StatelessWidget {
  final int classroomId;
  final int studentId;

  const StudentResultPage({
    super.key,
    required this.classroomId,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: const Text("My Results"),
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder(
        stream: Supabase.instance.client
            .from('student_marks')
            .stream(primaryKey: ['id'])
            .eq('student_id', studentId),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final data = snapshot.data as List<Map<String, dynamic>>;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, i) {
              return _buildResultFolder(
                data[i]['exam_name'] ?? "Exam",
                data[i]['marks'].toString(),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildResultFolder(String examName, String marks) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            examName,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              marks,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
