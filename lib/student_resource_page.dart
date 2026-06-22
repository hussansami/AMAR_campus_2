import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';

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

  void _showFilePreview(String url, String title) {
    // Google Docs Viewer ব্যবহার করে ফাইলটি অ্যাপের ভেতরে রেন্ডার করা হচ্ছে
    final String previewUrl =
        "https://docs.google.com/viewer?url=${Uri.encodeComponent(url)}&embedded=true";

    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(10),
        backgroundColor: const Color(0xFF0F111A),
        child: Column(
          children: [
            // কাস্টম হেডার
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: const BoxDecoration(color: Colors.black26),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    color: Colors.grey[900],
                    onSelected: (value) async {
                      if (value == 'download') {
                        // মেনু থেকে ডাউনলোডে ক্লিক করলে ফাইল ডাউনলোড হবে
                        await launchUrl(
                          Uri.parse(url),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'download',
                        child: Text(
                          "Download",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // ফাইল লোড করার ইন-অ্যাপ ওয়েবভিউ
            Expanded(
              child: InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri(previewUrl)),
                initialSettings: InAppWebViewSettings(javaScriptEnabled: true),
              ),
            ),
          ],
        ),
      ),
    );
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
                "No lectures uploaded.",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _lectures.length,
              itemBuilder: (context, index) {
                final lecture = _lectures[index];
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
                    // ফাইল ওপেন করার জন্য পপ-আপ কল করা হচ্ছে
                    onTap: () => _showFilePreview(fileUrl, lectureTitle),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.file_download_rounded,
                        color: Colors.blueAccent,
                      ),
                      onPressed: () => launchUrl(
                        Uri.parse(fileUrl),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
