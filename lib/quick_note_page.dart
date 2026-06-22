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

  bool _isSaving = false;

  // ✅ local cache for instant UI update (fix delete lag)
  List<Map<String, dynamic>> _localNotes = [];

  // SAVE
  Future<void> _saveNote() async {
    final user = _supabase.auth.currentUser;

    if (_isSaving) return;

    if (user == null || _contentController.text.trim().isEmpty) return;

    setState(() => _isSaving = true);

    try {
      await _supabase.from('quick_note').insert({
        'user_id': user.id,
        'notes_title': _titleController.text.trim().isEmpty
            ? 'Untitled'
            : _titleController.text.trim(),
        'notes': _contentController.text.trim(),
      });

      _titleController.clear();
      _contentController.clear();
      FocusScope.of(context).unfocus();
    } catch (e) {
      debugPrint("Error saving: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // DELETE (instant UI remove + DB delete)
  Future<void> _deleteNote(int id) async {
    setState(() {
      _localNotes.removeWhere((e) => e['id'] == id);
    });

    try {
      await _supabase.from('quick_note').delete().eq('id', id);
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _supabase.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      appBar: AppBar(
        title: const Text("Quick Notes", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // INPUT UI SAME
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

                      ElevatedButton(
                        onPressed: _isSaving ? null : _saveNote,
                        child: _isSaving
                            ? const CircularProgressIndicator()
                            : const Text("Save Note"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const Divider(color: Colors.white12),

          // LIST SECTION
          Expanded(
            child: userId == null
                ? const Center(
                    child: Text(
                      "Please Login",
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _supabase
                        .from('quick_note')
                        .stream(primaryKey: ['id'])
                        .eq('user_id', userId)
                        .order('created_at', ascending: false),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      // ✅ FIX 1: merge stream + local delete state
                      final raw = snapshot.data!;

                      // deduplicate by id (IMPORTANT FIX)
                      final Map<dynamic, Map<String, dynamic>> map = {};

                      for (final item in raw) {
                        map[item['id']] = item;
                      }

                      _localNotes = map.values.toList();

                      return ListView.builder(
                        itemCount: _localNotes.length,
                        itemBuilder: (context, index) {
                          final note = _localNotes[index];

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
