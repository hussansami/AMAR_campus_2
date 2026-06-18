import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AssignmentPage extends StatefulWidget {
  final int assignmentId;
  const AssignmentPage({super.key, required this.assignmentId});

  @override
  State<AssignmentPage> createState() => _AssignmentPageState();
}

class _AssignmentPageState extends State<AssignmentPage> {
  final _supabase = Supabase.instance.client;

  Map<String, dynamic>? _assignment;
  List<dynamic> _submittedList = [];
  List<dynamic> _pendingList = [];
  bool _isLoading = true;
  bool _viewSubmitted = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final assign = await _supabase
          .from('assignments')
          .select()
          .eq('id', widget.assignmentId)
          .single();

      // প্রোফাইল ডাটা যাতে মিস না হয় তার জন্য এভাবে জয়েন করুন
      final submitted = await _supabase
          .from('student_submissions')
          .select('*, profiles(full_name)')
          .eq('assignment_id', widget.assignmentId);

      final allStudents = await _supabase
          .from('student_classroom')
          .select('student_id, profiles(full_name)')
          .eq('classroom_id', assign['classroom_id']);

      if (mounted) {
        setState(() {
          _assignment = assign;
          _submittedList = (submitted as List);
          // সাবমিট করা স্টুডেন্টদের আইডি আলাদা করে ফিল্টার করা
          List submittedIds = _submittedList
              .map((s) => s['student_id'])
              .toList();
          _pendingList = (allStudents as List)
              .where((s) => !submittedIds.contains(s['student_id']))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F111A),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                Text(
                  _assignment?['title']?.toString() ?? 'Assignment',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // Description Box
            Container(
              margin: const EdgeInsets.symmetric(vertical: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Description",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _assignment?['description']?.toString() ??
                        'No description provided.',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Tabs
            Row(
              children: [
                _tab(
                  "Submitted (${_submittedList.length})",
                  _viewSubmitted,
                  () => setState(() => _viewSubmitted = true),
                ),
                const SizedBox(width: 10),
                _tab(
                  "Pending (${_pendingList.length})",
                  !_viewSubmitted,
                  () => setState(() => _viewSubmitted = false),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // List Rendering with deep safety check
            ...(_viewSubmitted ? _submittedList : _pendingList).map((item) {
              // Safety: চেক করছে profile ম্যাপটি আছে কি না
              final profile = item['profiles'];
              final String name = (profile != null && profile is Map)
                  ? (profile['full_name']?.toString() ?? 'Unknown')
                  : 'Unknown';
              final String id = item['student_id']?.toString() ?? 'N/A';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(Icons.person, color: Colors.purpleAccent),
                  title: Text(
                    name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    "ID: $id",
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _tab(String title, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.purpleAccent
                : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
