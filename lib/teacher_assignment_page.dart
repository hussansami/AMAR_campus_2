import 'package:flutter/material.dart';

class TeacherAssignmentPage extends StatefulWidget {
  final int classroomId;
  final String classroomName;
  const TeacherAssignmentPage({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  @override
  State<TeacherAssignmentPage> createState() => _TeacherAssignmentPageState();
}

class _TeacherAssignmentPageState extends State<TeacherAssignmentPage> {
  // আপনার রিকোয়ারমেন্ট: কোনো অ্যাসাইনমেন্ট না থাকলে পেজ খালি থাকবে
  // টেস্ট করার জন্য নিচে দুটি ডামি কাস্টম ফোল্ডার ডাটা দেওয়া হলো (ডাটাবেস কানেক্ট করলে এটা ডাইনামিক হবে)
  final List<Map<String, dynamic>> _assignments = [
    {
      "id": 1,
      "title": "Mid Term Assignment",
      "due_date": "25 June 2026",
      "submitted": 5,
      "remaining": 35,
    },
    {
      "id": 2,
      "title": "Lab Report 01",
      "due_date": "18 June 2026",
      "submitted": 12,
      "remaining": 28,
    },
  ];

  // আপনার রিকোয়ারমেন্ট: ৩-ডট মেনুতে ক্লিক করলে প্রেজেন্ট ডেট দেখাবে এবং আপডেট নিবে
  void _showThreeDotMenu(Map<String, dynamic> assignment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141622),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.more_time_rounded,
                  color: Colors.cyanAccent,
                ),
                title: const Text(
                  "Date Extend",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  "Present Due: ${assignment['due_date']}",
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showDateExtendDialog(assignment);
                },
              ),
              const Divider(color: Colors.white10),
              ListTile(
                leading: const Icon(
                  Icons.delete_sweep_rounded,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  "Delete Assignment",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // ডিলিট লজিক
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ডেট এক্সটেন্ড করার কাস্টম পপআপ
  void _showDateExtendDialog(Map<String, dynamic> assignment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Extend Due Date",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Present Date: ${assignment['due_date']}",
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 15),
            const Text(
              "Select New Extension Date...",
              style: TextStyle(color: Colors.cyanAccent, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white38),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purpleAccent,
            ),
            onPressed: () {
              // এখানে নতুন ডেট আপডেট হয়ে সেভ হবে
              Navigator.pop(context);
            },
            child: const Text(
              "Update Date",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // আপনার রিকোয়ারমেন্ট: কাস্টম ডাটা এন্ট্রি বটমশীট (যেহেতু আলাদা পেজ ডিলিট করেছেন)
  void _showCreateTaskSheet() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F111A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 30,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Deploy New Task",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: titleController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration("Assignment/Task Title"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: descController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration("Description..."),
            ),
            const SizedBox(height: 15),
            // আপনার রিকোয়ারমেন্ট: + Add File বাটন
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.purpleAccent),
              onPressed: () {},
              icon: const Icon(Icons.add_circle_outline),
              label: const Text(
                "Add File (PDF/Image)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            // আপনার রিকোয়ারমেন্ট: Select Submission Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.calendar_today,
                color: Colors.purpleAccent,
              ),
              title: const Text(
                "Select Submission Date",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              trailing: const Icon(Icons.arrow_drop_down, color: Colors.white),
              onTap: () {},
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
                onPressed: () {
                  // এখানে ডাটা এন্ট্রি নিয়ে ফোল্ডার তৈরি হবে
                  Navigator.pop(context);
                },
                child: const Text(
                  "LAUNCH FOLDER",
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
      hintStyle: const TextStyle(color: Colors.white30),
      filled: true,
      fillColor: Colors.white.withOpacity(0.04),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFF0F111A,
      ), // আপনার প্রিমিয়াম ডার্ক ব্যাকগ্রাউন্ড
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // আপনার রিকোয়ারমেন্ট: উপরে ক্লাসের নাম এবং নিচে ছোট করে অ্যাসাইনমেন্ট/টাস্ক লেখা
          Padding(
            padding: const EdgeInsets.only(
              top: 60,
              left: 24,
              right: 24,
              bottom: 15,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.classroomName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "ASSIGNMENT / TASK MANAGEMENT",
                  style: TextStyle(
                    color: Colors.purpleAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),

          // অ্যাসাইনমেন্ট লিস্ট এরিয়া
          Expanded(
            child: _assignments.isEmpty
                ? const Center(
                    child: Text(
                      "No tasks found. Create one below!",
                      style: TextStyle(color: Colors.white38),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    itemCount: _assignments.length,
                    itemBuilder: (context, index) {
                      final item = _assignments[index];
                      return _buildStylishFolderCard(item);
                    },
                  ),
          ),

          // আপনার রিকোয়ারমেন্ট: একদম নিচে স্ক্রিনের ফুল-উইডথ লম্বা ক্রিয়েট বাটন
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  elevation: 8,
                  shadowColor: Colors.purpleAccent.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed:
                    _showCreateTaskSheet, // ক্লিক করলে ডাটা এন্ট্রি পপআপ খুলবে
                icon: const Icon(
                  Icons.create_new_folder_rounded,
                  color: Colors.white,
                ),
                label: const Text(
                  "CREATE TASK / ASSIGNMENT",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // আপনার রিকোয়ারমেন্ট: চমৎকার স্টাইলিশ গ্লাস ফোল্ডার কার্ড ডিজাইন
  Widget _buildStylishFolderCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03), // প্রিমিয়াম গ্লাস ইফেক্ট
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.07),
        ), // গ্লাস বর্ডার সিলভার গ্লো
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            // ফোল্ডার আইকন থিম
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.folder_copy_rounded,
                color: Colors.purpleAccent,
                size: 28,
              ),
            ),
            // আপনার রিকোয়ারমেন্ট: ফোল্ডারের ওপরে টাইটেল এবং নিচে ডিউ ডেট
            title: Text(
              item['title'],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                "Due: ${item['due_date']}",
                style: const TextStyle(color: Colors.white38, fontSize: 13),
              ),
            ),
            // ৩ ডট মেনু বাটন
            trailing: IconButton(
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white54),
              onPressed: () => _showThreeDotMenu(item),
            ),
          ),

          // আপনার রিকোয়ারমেন্ট: ফোল্ডারের নিচে মিডেলে ছোট করে সাবমিশন কাউন্টার ট্র্যাকার
          InkWell(
            onTap: () {
              // এখানে ক্লিক করলে সাবমিশন ডিটেইলস পেজে নিয়ে যাবে
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withOpacity(0.05),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Text(
                  "Submitted: ${item['submitted']}  |  Remaining: ${item['remaining']}",
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
