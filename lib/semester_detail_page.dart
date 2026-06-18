import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ক্লিপবোর্ডে কোড কপি করার জন্য
import 'package:supabase_flutter/supabase_flutter.dart';
import 'classroom_dashboard.dart';

class SemesterDetailPage extends StatefulWidget {
  final int semesterId;
  final String semesterName;

  const SemesterDetailPage({
    super.key,
    required this.semesterId,
    required this.semesterName,
  });

  @override
  State<SemesterDetailPage> createState() => _SemesterDetailPageState();
}

class _SemesterDetailPageState extends State<SemesterDetailPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _classrooms = [];
  bool _isLoading = true;

  // ইনপুট কন্ট্রোলারসমূহ
  final _nameController = TextEditingController();
  final _batchController = TextEditingController();
  final _sectionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchClassrooms();
  }

  // ডাটাবেস থেকে ক্লাসরুম লিস্ট আনা
  Future<void> _fetchClassrooms() async {
    try {
      final data = await _supabase
          .from('classrooms')
          .select('*')
          .eq('semester_id', widget.semesterId);

      if (mounted) {
        setState(() {
          _classrooms = List<Map<String, dynamic>>.from(data);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ৬ ডিজিটের ইউনিক ক্লাসরুম কোড জেনারেটর
  String _generateUniqueCode() {
    final random = Random();
    const chars =
        'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // সহজে চেনা যায় এমন ক্যারেক্টার
    return List.generate(
      6,
      (index) => chars[random.nextInt(chars.length)],
    ).join();
  }

  // ইন-আউট ক্লাসরুম ক্রিয়েশন লজিক (আলাদা পেজ ছাড়া)
  Future<void> _createClassroom() async {
    if (_nameController.text.trim().isEmpty) return;

    final String generatedCode = _generateUniqueCode();
    final String fullClassName =
        "${_nameController.text.trim()} (${_batchController.text.trim()}-${_sectionController.text.trim()})";

    try {
      await _supabase.from('classrooms').insert({
        'semester_id': widget.semesterId,
        'classroom_name': fullClassName,
        'unique_code': generatedCode, // ডাটাবেসে সেভ হবে
      });

      // কন্ট্রোলার ক্লিয়ার করা
      _nameController.clear();
      _batchController.clear();
      _sectionController.clear();

      Navigator.pop(context); // বটমশীট বন্ধ হবে
      _fetchClassrooms(); // লিস্ট রিফ্রেশ
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to create: $e")));
    }
  }

  // ৩-ডট অপশন মেনু (কোড কপি এবং ডিলিট)
  void _showFolderOptions(Map<String, dynamic> classroom) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.copy_rounded,
                  color: Colors.greenAccent,
                ),
                title: const Text(
                  "Copy Classroom Code",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  "Code: ${classroom['unique_code'] ?? 'N/A'}",
                  style: const TextStyle(color: Colors.grey),
                ),
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: classroom['unique_code'] ?? ''),
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Classroom code copied to clipboard!"),
                    ),
                  );
                },
              ),
              const Divider(color: Colors.white10),
              ListTile(
                leading: const Icon(
                  Icons.delete_forever_rounded,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  "Delete Classroom",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _deleteSelectedClassroomDialog(
                    classroom['id'],
                    classroom['classroom_name'],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // কাস্টম ডাটা এন্ট্রি বটমশীট (আপনার আগের স্টাইলের পপআপ)
  void _showCreateClassroomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161925),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 25,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Create New Classroom",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration("Classroom Name (e.g. phy_2221)"),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _batchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration("Batch"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _sectionController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration("Section"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _createClassroom,
                child: const Text(
                  "CREATE CLASSROOM",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
      filled: true,
      fillColor: Colors.white.withOpacity(0.04),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  // আপনার রিকোয়ারমেন্ট অনুযায়ী কাস্টম ডিলিট ফাংশন
  Future<void> _deleteClassroom(int classroomId, String classroomName) async {
    try {
      final students = await _supabase
          .from('student_classroom')
          .select('id')
          .eq('classroom_id', classroomId);

      if (students.isNotEmpty) {
        bool? confirmDelete = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            title: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                SizedBox(width: 10),
                Text(
                  "Warning!",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Text(
              "There are ${students.length} student(s) joined in '$classroomName'.\n\n"
              "Are you sure you want to delete it anyway?",
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Delete Anyway",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );

        if (confirmDelete != true) return;
      }

      await _supabase
          .from('student_classroom')
          .delete()
          .eq('classroom_id', classroomId);
      await _supabase.from('classrooms').delete().eq('id', classroomId);
      _fetchClassrooms();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("'$classroomName' has been deleted successfully."),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Delete failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: Text(
          widget.semesterName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // আপনার রিকোয়ারমেন্ট: নিচে ক্রিয়েট ক্লাসরুম অপশন থাকবে লম্বা বাটনে
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FloatingActionButton.extended(
            onPressed:
                _showCreateClassroomSheet, // ক্লিক করলে ডাটা এন্ট্রি ইন-অ্যাপ অপশন খুলবে
            backgroundColor: const Color.fromARGB(255, 60, 24, 66),
            icon: const Icon(Icons.add_box_rounded, color: Colors.white),
            label: const Text(
              "CREATE CLASSROOM",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : _classrooms.isEmpty
          ? const Center(
              child: Text(
                "No classrooms created yet.",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(
                top: 10,
                left: 20,
                right: 20,
                bottom: 90,
              ), // বাটনের জন্য নিচে স্পেস রাখা হয়েছে
              itemCount: _classrooms.length,
              itemBuilder: (context, index) {
                final classroom = _classrooms[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 5,
                    ),
                    title: Text(
                      classroom['classroom_name'] ?? 'Unknown Class',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      "Code: ${classroom['unique_code'] ?? 'N/A'}",
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_vert, color: Colors.white54),
                      onPressed: () =>
                          _showFolderOptions(classroom), // ৩-ডট অপশন
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ClassroomDashboard(
                            classroomId: classroom['id'],
                            classroomName: classroom['classroom_name'],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  void _deleteSelectedClassroomDialog(int id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          "Delete Classroom",
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          "Are you sure you want to delete '$name'?",
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _deleteClassroom(id, name);
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }
}
