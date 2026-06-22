import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'student_classroom_dashboard.dart';

class MyClassroomsPage extends StatefulWidget {
  const MyClassroomsPage({super.key});

  @override
  State<MyClassroomsPage> createState() => _MyClassroomsPageState();
}

class _MyClassroomsPageState extends State<MyClassroomsPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _myClasses = [];
  bool _isSelectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _fetchMyClasses();
  }

  Future<void> _fetchMyClasses() async {
    final userId = _supabase.auth.currentUser!.id;
    final data = await _supabase
        .from('student_classroom')
        .select('classroom_id, classrooms(id, classroom_name)')
        .eq('student_id', userId);

    if (mounted) {
      setState(() => _myClasses = List<Map<String, dynamic>>.from(data));
    }
  }

  Future<void> _joinClassroom(String code, String roll, String name) async {
    try {
      final classroom = await _supabase
          .from('classrooms')
          .select('id')
          .eq('unique_code', code)
          .maybeSingle();

      if (classroom == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid Classroom Code!")),
        );
        return;
      }

      int classroomId = classroom['id'];
      String userId = _supabase.auth.currentUser!.id;

      final existing = await _supabase
          .from('student_classroom')
          .select('id')
          .eq('student_id', userId)
          .eq('classroom_id', classroomId)
          .maybeSingle();

      if (existing != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("You are already joined in this classroom!"),
          ),
        );
        return;
      }

      await _supabase.from('student_classroom').insert({
        'student_id': userId,
        'classroom_id': classroomId,
        'class_roll': roll,
        'name': name,
      });

      _fetchMyClasses();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Joined Successfully!")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to join!")));
    }
  }

  Future<void> _deleteSelected() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete"),
        content: const Text("Remove selected classrooms?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final userId = _supabase.auth.currentUser!.id;
      for (int classroomId in _selectedIds) {
        await _supabase
            .from('student_classroom')
            .delete()
            .eq('student_id', userId)
            .eq('classroom_id', classroomId);
      }
      setState(() {
        _isSelectionMode = false;
        _selectedIds.clear();
      });
      await _fetchMyClasses();
    }
  }

  void _showJoinDialog() {
    final codeCtrl = TextEditingController(),
        rollCtrl = TextEditingController(),
        nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Join Classroom"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(labelText: "Unique Code"),
            ),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Full Name *"),
            ),
            TextField(
              controller: rollCtrl,
              decoration: const InputDecoration(labelText: "Roll Number *"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty ||
                  rollCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Name and Roll Number are required!"),
                  ),
                );
                return;
              }
              _joinClassroom(codeCtrl.text, rollCtrl.text, nameCtrl.text);
              Navigator.pop(context);
            },
            child: const Text("Join"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          "My Classrooms",
          style: TextStyle(
            color: Colors.greenAccent,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isSelectionMode ? Icons.delete_forever : Icons.delete,
              color: Colors.white,
            ),
            onPressed: () {
              if (_isSelectionMode)
                _deleteSelected();
              else
                setState(() => _isSelectionMode = true);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _myClasses.length,
              itemBuilder: (context, i) {
                // classroom_id সরাসরি top-level থেকে নাও
                final classroomId = _myClasses[i]['classroom_id'] as int;
                final c = _myClasses[i]['classrooms'] ?? {};
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          leading: _isSelectionMode
                              ? Checkbox(
                                  value: _selectedIds.contains(classroomId),
                                  onChanged: (_) => setState(
                                    () => _selectedIds.contains(classroomId)
                                        ? _selectedIds.remove(classroomId)
                                        : _selectedIds.add(classroomId),
                                  ),
                                )
                              : null,
                          title: Text(
                            (c['classroom_name'] ?? "Unknown Class").toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StudentClassroomDashboard(
                                classroomId: classroomId,
                                classroomName:
                                    (c['classroom_name'] ?? "Unknown")
                                        .toString(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _showJoinDialog,
                child: const Text(
                  "Join Classroom",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
