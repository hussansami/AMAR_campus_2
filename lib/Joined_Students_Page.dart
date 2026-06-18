// JoinedStudentsPage.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class JoinedStudentsPage extends StatelessWidget {
  final String classroomId;
  const JoinedStudentsPage({super.key, required this.classroomId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D0D0D), // অ্যাপের থিম কালার
      appBar: AppBar(
        title: Text("Joined Students"),
        backgroundColor: Colors.transparent,
      ),
      body: FutureBuilder(
        future: Supabase.instance.client
            .from('student_classroom')
            .select(
              'profiles(full_name, id_number, phone, batch, dept, section, avatar_url)',
            )
            .eq('classroom_id', classroomId),
        builder: (context, AsyncSnapshot snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final students = snapshot.data as List;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Total Students: ${students.length}",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final p = students[index]['profiles'];
                    return Card(
                      color: Color(0xFF1E1E1E),
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(p['avatar_url'] ?? ''),
                        ),
                        title: Text(
                          p['full_name'],
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          "ID: ${p['id_number']} | Sec: ${p['section']}",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
