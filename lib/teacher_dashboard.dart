import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:ui';
import 'semester_detail_page.dart'; // নিশ্চিত করুন যে এই ফাইলটি তৈরি করা আছে

class TeacherDashboard extends StatefulWidget {
  final String userName;
  const TeacherDashboard({super.key, required this.userName});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final _supabase = Supabase.instance.client;
  final TextEditingController _semesterController = TextEditingController();
  List<dynamic> _semesters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSemesters();
  }

  // --- SUPABASE: FETCH DATA ---
  Future<void> _fetchSemesters() async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('semesters')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: true);
      setState(() {
        _semesters = data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching: $e");
    }
  }

  // --- SUPABASE: ADD DATA ---
  Future<void> _addSemester(String name) async {
    final userId = _supabase.auth.currentUser!.id;
    await _supabase.from('semesters').insert({
      'semester_name': name,
      'user_id': userId,
    });
    _fetchSemesters();
  }

  // --- SUPABASE: RENAME DATA ---
  Future<void> _renameSemester(int id, String newName) async {
    await _supabase
        .from('semesters')
        .update({'semester_name': newName})
        .eq('id', id);
    _fetchSemesters();
  }

  // --- SUPABASE: DELETE DATA ---
  Future<void> _deleteSemester(int id) async {
    await _supabase.from('semesters').delete().eq('id', id);
    _fetchSemesters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A), // Dark Navy/Black
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              // --- HEADER SECTION ---
              Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white10,
                    child: Icon(Icons.person, color: Colors.white70),
                  ),
                  const SizedBox(width: 15),
                  Text(
                    widget.userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  // Header 3-dot Menu
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white70),
                    color: const Color(0xFF1C1F2E),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'profile',
                        child: Text(
                          "Edit Profile",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'logout',
                        child: Text(
                          "Logout",
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // --- SEMESTER LIST SECTION ---
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: _semesters.length,
                        itemBuilder: (context, index) {
                          final item = _semesters[index];
                          return _buildGlassFolder(
                            item['id'],
                            item['semester_name'],
                          );
                        },
                      ),
              ),

              // --- ADD SEMESTER BUTTON (FIXED AT BOTTOM) ---
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10, bottom: 5),
                child: ElevatedButton.icon(
                  onPressed: () => _showAddDialog(),
                  icon: const Icon(Icons.add_rounded, size: 28),
                  label: const Text(
                    "Add Semester",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E54C8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // --- BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0F111A),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.white24,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active),
            label: "Alert",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Calendar",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }

  // --- GLASSMORPHIC FOLDER WIDGET ---
  Widget _buildGlassFolder(int id, String name) {
    return GestureDetector(
      onTap: () {
        // --- নেভিগেশন লজিক ---
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                SemesterDetailPage(semesterId: id, semesterName: name),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Colors.orangeAccent, Colors.redAccent],
                    ).createShader(bounds),
                    child: const Icon(
                      Icons.folder_rounded,
                      size: 42,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz, color: Colors.white38),
                    color: const Color(0xFF1C1F2E),
                    onSelected: (val) {
                      if (val == 'delete') _deleteSemester(id);
                      if (val == 'rename') _showRenameDialog(id, name);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'rename',
                        child: Text(
                          "Rename",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          "Delete",
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- DIALOGS: ADD & RENAME ---
  void _showAddDialog() {
    _semesterController.clear();
    showDialog(
      context: context,
      builder: (context) => _buildCustomDialog(
        "Add Semester",
        "Create",
        (val) => _addSemester(val),
      ),
    );
  }

  void _showRenameDialog(int id, String oldName) {
    _semesterController.text = oldName;
    showDialog(
      context: context,
      builder: (context) => _buildCustomDialog(
        "Rename Semester",
        "Update",
        (val) => _renameSemester(id, val),
      ),
    );
  }

  Widget _buildCustomDialog(
    String title,
    String btnText,
    Function(String) onConfirm,
  ) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1C1F2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      content: TextField(
        controller: _semesterController,
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Enter name",
          hintStyle: const TextStyle(color: Colors.white24),
          filled: true,
          fillColor: Colors.black26,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
        ),
        ElevatedButton(
          onPressed: () {
            if (_semesterController.text.isNotEmpty) {
              onConfirm(_semesterController.text);
              Navigator.pop(context);
            }
          },
          child: Text(btnText),
        ),
      ],
    );
  }
}
