import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:ui';

class QuickNotePage extends StatefulWidget {
  const QuickNotePage({super.key});

  @override
  State<QuickNotePage> createState() => _QuickNotePageState();
}

class _QuickNotePageState extends State<QuickNotePage> {
  final _supabase = Supabase.instance.client;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  // Save Function
  Future<void> _saveNote() async {
    if (_contentController.text.isEmpty) return;
    try {
      await _supabase.from('quick_note').insert({
        'user_id': _supabase.auth.currentUser!.id,
        'notes_title': _titleController.text.isEmpty
            ? 'Untitled'
            : _titleController.text,
        'notes': _contentController.text,
        // created_at এখান থেকে সরিয়ে নেওয়া হয়েছে।
        // Supabase টেবিল এডিটরে গিয়ে created_at কলামের Default Value হিসেবে now() সেট করে নিন।
      });
      _titleController.clear();
      _contentController.clear();
      FocusScope.of(context).unfocus();
    } catch (e) {
      debugPrint("Error saving: $e");
    }
  }

  // Delete Function
  Future<void> _deleteNote(int id) async {
    try {
      await _supabase.from('quick_note').delete().eq('id', id);
    } catch (e) {
      debugPrint("Error deleting: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      appBar: AppBar(
        title: const Text("Quick Notes", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          // Glass Effect Input Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white.withOpacity(0.05),
                  child: Column(
                    children: [
                      TextField(
                        controller: _titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Title",
                          hintStyle: TextStyle(color: Colors.white30),
                          border: InputBorder.none,
                        ),
                      ),
                      const Divider(color: Colors.white10),
                      TextField(
                        controller: _contentController,
                        style: const TextStyle(color: Colors.white),
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: "Note content...",
                          hintStyle: TextStyle(color: Colors.white30),
                          border: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveNote,
                          child: const Text("Save Note"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Divider(color: Colors.white12),
          // Notes List Section
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('quick_note')
                  .stream(primaryKey: ['id'])
                  .order('created_at', ascending: false),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notes = snapshot.data!;
                return ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Card(
                      color: Colors.white.withOpacity(0.05),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        title: Text(
                          note['notes_title'] ?? 'Untitled',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          note['notes'] ?? '',
                          style: const TextStyle(color: Colors.white60),
                          maxLines: 2,
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => _deleteNote(note['id']),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
