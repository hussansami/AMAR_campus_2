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
import 'onboarding_screen.dart'; // assuming your main.dart handles onboarding/login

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

  void _reloadAvatar() => setState(() => _avatarKey = UniqueKey());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      endDrawer: _buildCustomDrawer(context), // define a new right drawer
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              // HEADER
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
                          radius: 26,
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
                        onPressed: () => Scaffold.of(
                          context,
                        ).openEndDrawer(), // open right drawer
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // SEMESTER LIST
              Expanded(
                flex: 2,
                child: ListView.builder(
                  itemCount: _semesters.length,
                  itemBuilder: (ctx, i) => _buildFolder(_semesters[i]),
                ),
              ),

              // ADD BUTTON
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

              // TODAY'S SCHEDULE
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
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
            onPressed: () => _deleteSemester(item['id']),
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

  Widget _buildTodaySchedule() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabase
          .from('todos')
          .stream(primaryKey: ['id'])
          .eq('user_id', _supabase.auth.currentUser!.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());

        // আজকের ডেট ফরম্যাট করা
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
                        // navigate back to onboarding/login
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
              const Padding(
                padding: EdgeInsets.only(bottom: 20.0),
                child: Column(
                  children: [
                    Text(
                      "Developed by",
                      style: TextStyle(color: Colors.white24, fontSize: 12),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "Samian Hussan • Shahala Neaz • Rasidul Houqe",
                      style: TextStyle(
                        color: Colors.blueAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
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
