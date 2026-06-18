import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentSubmitPage extends StatefulWidget {
  final Map<String, dynamic> assignment;
  const StudentSubmitPage({super.key, required this.assignment});

  @override
  State<StudentSubmitPage> createState() => _StudentSubmitPageState();
}

class _StudentSubmitPageState extends State<StudentSubmitPage> {
  final _supabase = Supabase.instance.client;
  final _commentController = TextEditingController();
  PlatformFile? _pickedFile;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );

    if (result != null) {
      setState(() {
        _pickedFile = result.files.first;
      });
    }
  }

  Future<void> _submitTask() async {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please attach an assignment file first!",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final userId = _supabase.auth.currentUser!.id;
      final fileBytes = _pickedFile!.bytes;
      final fileName =
          "${DateTime.now().millisecondsSinceEpoch}_${_pickedFile!.name}";

      // ১. Supabase Storage বালতিতে ফাইল আপলোড করা
      await _supabase.storage
          .from('submissions')
          .uploadBinary(fileName, fileBytes!);

      // ২. ফাইলের পাবলিক URL তৈরি করা
      final String fileUrl = _supabase.storage
          .from('submissions')
          .getPublicUrl(fileName);

      // ৩. ডাটাবেসের student_submissions টেবিলে কমেন্টসহ এন্ট্রি দেওয়া
      await _supabase.from('student_submissions').insert({
        'assignment_id': widget.assignment['id'],
        'student_id': userId,
        'file_url': fileUrl,
        'comment': _commentController.text
            .trim(), // টিচারের জন্য কমেন্ট এন্ট্রি
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Assignment submitted successfully!",
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Upload failed: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ব্যাক বাটন হেডার
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    "Submit Assignment",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // টাইটেল
              Text(
                widget.assignment['title'] ?? 'Untitled Task',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              // ডেসক্রিপশন বক্স
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Instructions:",
                      style: TextStyle(
                        color: Colors.purpleAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.assignment['task_description'] ??
                          'No description provided.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // ফাইল আপলোডার এরিয়া (FontWeight ফিক্স করা হয়েছে)
              const Text(
                "Attach Files",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _isUploading ? null : _pickFile,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 26,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.01),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.purpleAccent.withOpacity(0.25),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _pickedFile != null
                            ? Icons.picture_as_pdf_rounded
                            : Icons.cloud_upload_outlined,
                        color: Colors.purpleAccent,
                        size: 36,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _pickedFile != null
                            ? _pickedFile!.name
                            : "Click to select assignment file",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _pickedFile != null
                              ? Colors.white
                              : Colors.white38,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // কমেন্ট বক্স (FontWeight ফিক্স করা হয়েছে)
              const Text(
                "Add a note for teacher",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _commentController,
                maxLines: 2,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Write a comment or status here...",
                  hintStyle: const TextStyle(
                    color: Colors.white24,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.02),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.05),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.purpleAccent),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // সাবমিট বাটন
              _isUploading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.purpleAccent,
                      ),
                    )
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purpleAccent,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 5,
                        shadowColor: Colors.purpleAccent.withOpacity(0.3),
                      ),
                      onPressed: _submitTask,
                      child: const Text(
                        "SUBMIT WORK",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
