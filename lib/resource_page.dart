import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ResourcePage extends StatefulWidget {
  final String? parentId;
  final String title;
  final String classroomId;

  const ResourcePage({
    super.key,
    this.parentId,
    this.title = "Resources",
    required this.classroomId,
  });

  @override
  State<ResourcePage> createState() => _ResourcePageState();
}

class _ResourcePageState extends State<ResourcePage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _resources = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchResources();
  }

  Future<void> _fetchResources() async {
    final response = await _supabase
        .from('lectures')
        .select('*')
        .eq('classroom_id', widget.classroomId)
        .filter(
          'parent_id',
          widget.parentId == null ? 'is' : 'eq',
          widget.parentId,
        )
        .order('is_folder', ascending: false);

    setState(() {
      _resources = List<Map<String, dynamic>>.from(response);
      _isLoading = false;
    });
  }

  // ফোল্ডার তৈরির ফাংশন
  void _showCreateFolderDialog() {
    TextEditingController folderController = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("New Folder"),
        content: TextField(
          controller: folderController,
          decoration: const InputDecoration(hintText: "Folder Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await _supabase.from('lectures').insert({
                'title': folderController.text,
                'is_folder': true,
                'parent_id': widget.parentId,
                'classroom_id': widget.classroomId,
              });
              Navigator.pop(context);
              _fetchResources();
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  // ফাইল আপলোডের ফাংশন
  Future<void> _showUploadDialog() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      TextEditingController nameController = TextEditingController(
        text: result.files.single.name,
      );
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text("File Name"),
          content: TextField(controller: nameController),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final file = result.files.single;
                final String safeName =
                    DateTime.now().millisecondsSinceEpoch.toString() +
                    "_" +
                    nameController.text.replaceAll(
                      RegExp(r'[^a-zA-Z0-9._-]'),
                      '_',
                    );
                try {
                  await _supabase.storage
                      .from('lecture-files')
                      .uploadBinary(
                        safeName,
                        file.bytes!,
                        fileOptions: const FileOptions(
                          contentType: 'application/octet-stream',
                          upsert: true,
                        ),
                      );
                  final url = _supabase.storage
                      .from('lecture-files')
                      .getPublicUrl(safeName);
                  await _supabase.from('lectures').insert({
                    'title': nameController.text,
                    'file_url': url,
                    'is_folder': false,
                    'parent_id': widget.parentId,
                    'classroom_id': widget.classroomId,
                  });
                  _fetchResources();
                } catch (e) {
                  debugPrint("Upload Error: $e");
                }
              },
              child: const Text("Upload"),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _deleteItem(Map<String, dynamic> item) async {
    await _supabase.from('lectures').delete().eq('id', item['id']);
    _fetchResources();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.2,
              ),
              itemCount: _resources.length,
              itemBuilder: (context, i) {
                final item = _resources[i];
                return GestureDetector(
                  onTap: () async {
                    if (item['is_folder'] == true) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResourcePage(
                            parentId: item['id'],
                            title: item['title'],
                            classroomId: widget.classroomId,
                          ),
                        ),
                      );
                    } else if (item['file_url'] != null) {
                      final Uri url = Uri.parse(item['file_url']);
                      if (await canLaunchUrl(url)) await launchUrl(url);
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                item['is_folder'] == true
                                    ? Icons.folder
                                    : Icons.picture_as_pdf,
                                color: Colors.blueAccent,
                                size: 50,
                              ),
                              Text(
                                item['title'],
                                style: const TextStyle(color: Colors.white),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: PopupMenuButton(
                            icon: const Icon(
                              Icons.more_vert,
                              color: Colors.white,
                            ),
                            onSelected: (value) {
                              if (value == 'delete') _deleteItem(item);
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  "Delete",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          builder: (c) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text("Create Folder"),
                onTap: () {
                  Navigator.pop(context);
                  _showCreateFolderDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.upload),
                title: const Text("Upload File"),
                onTap: () {
                  Navigator.pop(context);
                  _showUploadDialog();
                },
              ),
            ],
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
