import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart'; // ফাইল ওপেন/ডাউনলোডের জন্য ইম্পোর্ট

class StudentResourcePage extends StatefulWidget {
  final int classroomId;
  final String classroomName;

  const StudentResourcePage({
    super.key,
    required this.classroomId,
    required this.classroomName,
  });

  @override
  State<StudentResourcePage> createState() => _StudentResourcePageState();
}

class _StudentResourcePageState extends State<StudentResourcePage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _lectures = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLectures();
  }

  Future<void> _fetchLectures() async {
    try {
      final data = await _supabase
          .from('lectures')
          .select('*')
          .eq('classroom_id', widget.classroomId);

      if (mounted) {
        setState(() {
          _lectures = List<Map<String, dynamic>>.from(data);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ফাইল ওপেন বা ডাউনলোড করার মূল ফাংশন
  Future<void> _openOrDownloadFile(String? urlString, String title) async {
    if (urlString == null || urlString.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("File URL not found!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final Uri url = Uri.parse(urlString);

    try {
      // ব্রাউজারে নতুন ট্যাবে ফাইলটি (PDF/Image/Link) ওপেন বা ডাউনলোড করবে
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $urlString';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Could not open file: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.classroomName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            const Text(
              "Resources",
              style: TextStyle(
                fontSize: 12,
                color: Colors.blueAccent,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : _lectures.isEmpty
          ? const Center(
              child: Text(
                "No lectures uploaded for this classroom.",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _lectures.length,
              itemBuilder: (context, index) {
                final lecture = _lectures[index];
                // আপনার ডাটাবেসের কলামের নাম অনুযায়ী 'file_url' বা সঠিক নাম দিন
                final fileUrl = lecture['file_url'];
                final lectureTitle = lecture['title'] ?? 'Lecture File';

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
                      vertical: 8,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Icon(
                        Icons.picture_as_pdf_rounded,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      lectureTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // ১. পুরো লেকচার কার্ডে ক্লিক করলে ফাইল শো/ওপেন হবে
                    onTap: () => _openOrDownloadFile(fileUrl, lectureTitle),

                    // ২. ডানদিকের ডাউনলোড বাটনে ক্লিক করলেও ডাউনলোড/ওপেন হবে
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.file_download_rounded,
                        color: Colors.blueAccent,
                      ),
                      onPressed: () =>
                          _openOrDownloadFile(fileUrl, lectureTitle),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
