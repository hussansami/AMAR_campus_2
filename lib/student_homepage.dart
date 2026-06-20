import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'my_classrooms_page.dart';
import 'profile_page.dart';
import 'pomodoro_timer.dart';
import 'todo_list.dart';
import 'blood_finding_page.dart';
import 'quick_links_page.dart';
import 'calculator_page.dart';
import 'quick_note_page.dart';

class StudentHomepage extends StatefulWidget {
  const StudentHomepage({super.key});

  @override
  State<StudentHomepage> createState() => _StudentHomepageState();
}

class _StudentHomepageState extends State<StudentHomepage> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [
    const StudentHomeContent(),
    const QuickNotePage(),
    const PomodoroTimerWidget(),
    const TodoListWidget(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      // Drawer যুক্ত করা হয়েছে
      endDrawer: Drawer(
        backgroundColor: const Color(0xFF161E30),
        width: MediaQuery.of(context).size.width * 0.7,
        child: Column(
          children: [
            const SizedBox(height: 80),
            _buildDrawerItem(
              'blood',
              'Find Blood',
              Icons.bloodtype,
              Colors.redAccent,
            ),
            _buildDrawerItem(
              'links',
              'Quick Links',
              Icons.link,
              Colors.blueAccent,
            ),
            _buildDrawerItem(
              'calc',
              'Calculator',
              Icons.calculate,
              Colors.greenAccent,
            ),
            const Divider(color: Colors.white12),
            _buildDrawerItem('logout', 'Logout', Icons.logout, Colors.grey),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.only(bottom: 30),
              child: Column(
                children: [
                  Text(
                    "Developed by",
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Samian Hussan • Shahala Neaz • Rasidul Houqe",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF050B18),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.note), label: "Notes"),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: "Pomodoro"),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: "Tasks"),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    String value,
    String text,
    IconData icon,
    Color color,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      onTap: () async {
        Navigator.pop(context);
        final supabase = Supabase.instance.client;
        if (value == 'blood')
          Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => BloodFindingPage()),
          );
        else if (value == 'links')
          Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const QuickLinksPage()),
          );
        else if (value == 'calc')
          Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => CalculatorPage()),
          );
        else if (value == 'logout') {
          await supabase.auth.signOut();
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        }
      },
    );
  }
}

class StudentHomeContent extends StatefulWidget {
  const StudentHomeContent({super.key});

  @override
  State<StudentHomeContent> createState() => _StudentHomeContentState();
}

class _StudentHomeContentState extends State<StudentHomeContent> {
  final _supabase = Supabase.instance.client;
  String _name = "Student";
  String? _avatarUrl;
  List<int> _enrolledClassroomIds = [];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _loadEnrolledClassrooms();
  }

  Future<void> _refreshData() async => await _loadProfileData();

  Future<void> _loadProfileData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    final data = await _supabase
        .from('profiles')
        .select('full_name, profile_url')
        .eq('id', user.id)
        .maybeSingle();
    if (data != null && mounted) {
      setState(() {
        _name = data['full_name'] ?? "Student";
        _avatarUrl = data['profile_url'];
      });
    }
  }

  Future<void> _loadEnrolledClassrooms() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    final data = await _supabase
        .from('student_classroom')
        .select('classroom_id')
        .eq('student_id', user.id);
    if (mounted) {
      setState(
        () => _enrolledClassroomIds = List<int>.from(
          data.map((e) => e['classroom_id']),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _supabase.auth.currentUser?.id;
    final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (c) => const ProfilePage()),
                    );
                    _refreshData();
                  },
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white24,
                    backgroundImage:
                        (_avatarUrl != null && _avatarUrl!.isNotEmpty)
                        ? NetworkImage(_avatarUrl!)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // এখানে PopupMenuButton এর পরিবর্তে IconButton দিয়ে endDrawer ওপেন করা হয়েছে
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (c) => const MyClassroomsPage()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blueAccent),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.class_, color: Colors.blueAccent),
                    SizedBox(width: 10),
                    Text(
                      "My Classrooms",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "All Notifications",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white10),
              ),
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _supabase
                    .from('announcements')
                    .stream(primaryKey: ['id'])
                    .order('created_at', ascending: false),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const Center(child: CircularProgressIndicator());
                  final announcements = snapshot.data!
                      .where(
                        (a) =>
                            _enrolledClassroomIds.contains(a['classroom_id']),
                      )
                      .toList();
                  return ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: announcements.length,
                    itemBuilder: (context, index) {
                      final item = announcements[index];
                      return FutureBuilder(
                        future: _supabase
                            .from('classrooms')
                            .select('classroom_name')
                            .eq('id', item['classroom_id'])
                            .maybeSingle(),
                        builder: (context, classSnap) {
                          String cName =
                              classSnap.data?['classroom_name'] ?? "Class";
                          String time = item['created_at'] != null
                              ? item['created_at'].toString().substring(11, 16)
                              : "";
                          return Dismissible(
                            key: Key(item['id'].toString()),
                            direction: DismissDirection.startToEnd,
                            onDismissed: (_) => _supabase
                                .from('announcements')
                                .delete()
                                .eq('id', item['id']),
                            background: Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 20),
                              color: Colors.redAccent,
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.03),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cName,
                                          style: const TextStyle(
                                            color: Colors.blueAccent,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          item['content'] ?? "",
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    time,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Today's Schedule",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white10),
              ),
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _supabase
                    .from('todos')
                    .stream(primaryKey: ['id'])
                    .eq('user_id', userId!),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const Center(child: CircularProgressIndicator());
                  final tasks = snapshot.data!
                      .where((t) => t['due_date'] == today)
                      .toList();
                  return ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) => ListTile(
                      title: Text(
                        tasks[index]['title'],
                        style: const TextStyle(color: Colors.white),
                      ),
                      leading: Icon(
                        Icons.task_alt,
                        color: (tasks[index]['is_done'] == true)
                            ? Colors.green
                            : Colors.blueAccent,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
