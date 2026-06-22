import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:ui';
import 'profile_page.dart';
import 'quick_note_page.dart';
import 'todo_list.dart';
import 'blood_finding_page.dart';
import 'quick_links_page.dart';
import 'calculator_page.dart';
import 'semester_detail_page.dart';
import 'onboarding_screen.dart';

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
  UniqueKey _avatarKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _fetchSemesters();
  }

  Future<void> _fetchSemesters() async {
    final data = await _supabase
        .from('semesters')
        .select()
        .eq('user_id', _supabase.auth.currentUser!.id)
        .order('created_at');
    if (mounted) setState(() => _semesters = data);
  }

  // reload func
  void _reloadAvatar() => setState(() => _avatarKey = UniqueKey());

  @override //top side
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      endDrawer: _buildCustomDrawer(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              Row(
                children: [
                  FutureBuilder<Map<String, dynamic>>(
                    key: _avatarKey,
                    future: _supabase
                        .from('profiles')
                        .select('avatar_url')
                        .eq('id', _supabase.auth.currentUser!.id)
                        .single(),
                    builder: (context, snapshot) {
                      String? url = snapshot.data?['avatar_url'];
                      return GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfilePage(),
                            ),
                          );
                          _reloadAvatar();
                        },
                        child: CircleAvatar(
                          radius: 29,
                          backgroundColor: Colors.white10,
                          backgroundImage: (url != null && url.isNotEmpty)
                              ? NetworkImage(url)
                              : null,
                          child: (url == null || url.isEmpty)
                              ? const Icon(Icons.person, color: Colors.white70)
                              : null,
                        ),
                      );
                    },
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
                  Builder(
                    builder: (context) {
                      return IconButton(
                        icon: const Icon(
                          Icons.more_vert,
                          color: Colors.white70,
                        ),
                        onPressed: () => Scaffold.of(context).openEndDrawer(),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // uporer box
              Expanded(
                flex: 2,
                child: ListView.builder(
                  itemCount: _semesters.length,
                  itemBuilder: (ctx, i) => _buildFolder(_semesters[i]),
                ),
              ),

              // Add sem
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: ElevatedButton(
                  onPressed: () => _showAddDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E54C8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Add Semester",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),

              // nicher box
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Today's Schedule",
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: _buildTodaySchedule(),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0F111A),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.white24,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuickNotePage()),
            );
          if (index == 2)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TodoListWidget()),
            );
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.note), label: "Note"),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: "Todo"),
        ],
      ),
    );
  }

  // sem fol
  Widget _buildFolder(dynamic item) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white10),
        ),
        child: ListTile(
          leading: const Icon(Icons.folder, color: Colors.amber),
          title: Text(
            item['semester_name'],
            style: const TextStyle(color: Colors.white),
          ),
          trailing: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            color: const Color(0xFF131520),
            onSelected: (value) {
              if (value == 'delete') {
                _confirmDelete(item['id']);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text(
                  'Delete',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SemesterDetailPage(
                semesterId: item['id'],
                semesterName: item['semester_name'],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(int id) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Semester"),
        content: const Text("Are you sure you want to delete this semester?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _deleteSemester(id);
    }
  }

  Widget _buildTodaySchedule() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabase
          .from('todos')
          .stream(primaryKey: ['id'])
          .eq('user_id', _supabase.auth.currentUser!.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());

        final String todayDate = DateTime.now().toString().split(' ')[0];
        final todayTasks = snapshot.data!
            .where((t) => t['due_date']?.toString().split(' ')[0] == todayDate)
            .toList();

        return ListView.builder(
          itemCount: todayTasks.length,
          itemBuilder: (ctx, i) => Material(
            color: Colors.transparent,
            child: ListTile(
              leading: const Icon(
                Icons.check_circle_outline,
                color: Colors.blueAccent,
              ),
              title: Text(
                todayTasks[i]['title'],
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }

  //rifght_side
  Widget _buildCustomDrawer(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.75,
          margin: const EdgeInsets.only(top: 60, bottom: 20, right: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF131520),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 20),
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.bloodtype,
                        color: Colors.redAccent,
                      ),
                      title: const Text(
                        "Find Blood",
                        style: TextStyle(color: Colors.white70),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BloodFindingPage(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.link, color: Colors.blueAccent),
                      title: const Text(
                        "Quick Links",
                        style: TextStyle(color: Colors.white70),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QuickLinksPage(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.calculate,
                        color: Colors.greenAccent,
                      ),
                      title: const Text(
                        "Calculator",
                        style: TextStyle(color: Colors.white70),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CalculatorPage(),
                          ),
                        );
                      },
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Divider(color: Colors.white24, thickness: 1),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.logout,
                        color: Colors.redAccent,
                      ),
                      title: const Text(
                        "Logout",
                        style: TextStyle(color: Colors.white70),
                      ),
                      onTap: () async {
                        Navigator.pop(context);
                        await _supabase.auth.signOut();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const OnboardingScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteSemester(int id) async {
    await _supabase.from('semesters').delete().eq('id', id);
    _fetchSemesters();
  }

  Future<void> _showAddDialog() async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Semester"),
        content: TextField(controller: _semesterController),
        actions: [
          TextButton(
            onPressed: () async {
              if (_semesterController.text.isNotEmpty) {
                await _supabase.from('semesters').insert({
                  'semester_name': _semesterController.text,
                  'user_id': _supabase.auth.currentUser!.id,
                });
                _semesterController.clear();
                _fetchSemesters();
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
