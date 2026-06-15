import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// এখানে আপনার স্টুডেন্ট ড্যাশবোর্ডের ফাইলটি ইম্পোর্ট করুন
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
  Set<int> _selectedIds = {};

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
      setState(() {
        _myClasses = List<Map<String, dynamic>>.from(data);
      });
    }
  }

  Future<void> _deleteSelectedClasses() async {
    final userId = _supabase.auth.currentUser!.id;
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "Delete Classrooms",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "Are you sure you want to remove selected classrooms?",
          style: TextStyle(color: Colors.grey),
        ),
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
      for (int id in _selectedIds) {
        await _supabase
            .from('student_classroom')
            .delete()
            .eq('student_id', userId)
            .eq('classroom_id', id);
      }
      setState(() {
        _isSelectionMode = false;
        _selectedIds.clear();
      });
      _fetchMyClasses();
    }
  }

  Future<void> _joinClassroom(String code) async {
    try {
      final classroom = await _supabase
          .from('classrooms')
          .select('id')
          .eq('unique_code', code)
          .single();
      int classroomId = classroom['id'];
      String userId = _supabase.auth.currentUser!.id;

      final existingEntry = await _supabase
          .from('student_classroom')
          .select('id')
          .eq('student_id', userId)
          .eq('classroom_id', classroomId);

      if (existingEntry.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("You have already joined this classroom!"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      await _supabase.from('student_classroom').insert({
        'student_id': userId,
        'classroom_id': classroomId,
      });
      _fetchMyClasses();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Successfully joined!")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid Code!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: const Text("My Classrooms"),
        backgroundColor: Colors.transparent,
        actions: [
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteSelectedClasses,
            )
          else
            PopupMenuButton(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (value) {
                if (value == 'delete') setState(() => _isSelectionMode = true);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: Text("Delete Classrooms"),
                ),
              ],
            ),
        ],
      ),
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.only(
              bottom: 100,
              top: 20,
              left: 20,
              right: 20,
            ),
            itemCount: _myClasses.length,
            itemBuilder: (context, index) {
              final classroom = _myClasses[index]['classrooms'];
              final id = classroom['id'];
              bool isSelected = _selectedIds.contains(id);

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.red.withOpacity(0.2)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isSelected
                        ? Colors.red
                        : Colors.white.withOpacity(0.1),
                  ),
                ),
                child: ListTile(
                  title: Text(
                    classroom['classroom_name'],
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: _isSelectionMode
                      ? Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: Colors.white,
                        )
                      : const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.blueAccent,
                        ),
                  onTap: () {
                    if (_isSelectionMode) {
                      setState(
                        () => isSelected
                            ? _selectedIds.remove(id)
                            : _selectedIds.add(id),
                      );
                    } else {
                      // এখানে স্টুডেন্ট ড্যাশবোর্ড পেজে নেভিগেট করা হচ্ছে
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => StudentClassroomDashboard(
                            classroomId: id,
                            classroomName: classroom['classroom_name'],
                          ),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: GestureDetector(
              onTap: () => _showJoinDialog(context),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                alignment: Alignment.center,
                child: const Text(
                  "Join Classroom",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showJoinDialog(BuildContext context) {
    final TextEditingController codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "Join Classroom",
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: codeController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter Unique Code",
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              _joinClassroom(codeController.text.trim());
              Navigator.pop(context);
            },
            child: const Text("Join"),
          ),
        ],
      ),
    );
  }
}
