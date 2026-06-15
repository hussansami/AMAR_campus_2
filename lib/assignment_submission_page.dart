import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AssignmentSubmissionPage extends StatefulWidget {
  final Map<String, dynamic> assignment;
  const AssignmentSubmissionPage({super.key, required this.assignment});

  @override
  State<AssignmentSubmissionPage> createState() =>
      _AssignmentSubmissionPageState();
}

class _AssignmentSubmissionPageState extends State<AssignmentSubmissionPage> {
  final _supabase = Supabase.instance.client;
  final _commentController = TextEditingController();
  bool _isUploading = false;

  int _getWordCount(String text) {
    if (text.trim().isEmpty) return 0;
    return text.trim().split(RegExp(r'\s+')).length;
  }

  Future<void> _processSubmission() async {
    final userId = _supabase.auth.currentUser!.id;
    int words = _getWordCount(_commentController.text);

    if (words < 50 || words > 160) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(
            "Comment must be between 50 and 160 words. Current words: $words",
          ),
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final checkRes = await _supabase
          .from('student_submissions')
          .select('id')
          .eq('assignment_id', widget.assignment['id'])
          .eq('student_id', userId);

      int pastAttempts = checkRes.length;

      if (pastAttempts > 0) {
        bool? doubleCheck = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1B1E2E),
            title: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
                SizedBox(width: 8),
                Text(
                  "Resubmission Alert",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ],
            ),
            content: Text(
              "You have already submitted once. Submitting again will be counted as Attempt ${pastAttempts + 1}! Do you want to submit anyway?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Confirm"),
              ),
            ],
          ),
        );

        if (doubleCheck != true) {
          setState(() => _isUploading = false);
          return;
        }
      }

      await _supabase.from('student_submissions').insert({
        'assignment_id': widget.assignment['id'],
        'student_id': userId,
        'comment': _commentController.text.trim(),
        'attempt_number': pastAttempts + 1,
        'file_url': 'https://storage.supabase.com/submitted_student_file.pdf',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Assignment submitted successfully!")),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    int currentWords = _getWordCount(_commentController.text);

    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: const Text(
          "Submit Task",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.assignment['title'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Task Instruction:",
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.assignment['task_description'] ??
                        'No instructions loaded.',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: _commentController,
              maxLines: 4,
              onChanged: (text) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Add your submission comment (50-160 words limit)...",
                hintStyle: const TextStyle(color: Colors.white30),
                filled: true,
                fillColor: Colors.white.withOpacity(0.04),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                counterText: "Words: $currentWords (Must be 50-160)",
                counterStyle: TextStyle(
                  color: (currentWords >= 50 && currentWords <= 160)
                      ? Colors.greenAccent
                      : Colors.redAccent,
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _isUploading ? null : _processSubmission,
                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        "Add Option & Submit",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
