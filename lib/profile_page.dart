import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  String? _avatarUrl;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _deptController;
  late TextEditingController _batchController;
  late TextEditingController _sectionController;
  late TextEditingController _studentIdController;
  late TextEditingController _birthdateController;
  late TextEditingController _bloodController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _deptController = TextEditingController();
    _batchController = TextEditingController();
    _sectionController = TextEditingController();
    _studentIdController = TextEditingController();
    _birthdateController = TextEditingController();
    _bloodController = TextEditingController();
    _phoneController = TextEditingController();

    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _deptController.dispose();
    _batchController.dispose();
    _sectionController.dispose();
    _studentIdController.dispose();
    _birthdateController.dispose();
    _bloodController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    try {
      setState(() => _isLoading = true);
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data != null && mounted) {
        setState(() {
          _nameController.text = data['full_name'] ?? '';
          _deptController.text = data['department'] ?? '';
          _batchController.text = data['batch'] ?? '';
          _sectionController.text = data['section'] ?? '';
          _studentIdController.text = data['student_id'] ?? '';
          _birthdateController.text = data['birthdate'] ?? '';
          _bloodController.text = data['blood_group'] ?? '';
          _phoneController.text = data['phone_number'] ?? '';
          _avatarUrl = data['profile_url'];
        });
      }
    } catch (e) {
      debugPrint("Load error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );
      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _webImage = bytes;
        _isLoading = true;
      });

      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final String fileName =
          '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String storagePath = 'avatars/$fileName';

      await _supabase.storage
          .from('profiles')
          .uploadBinary(
            storagePath,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );

      final String publicUrl = _supabase.storage
          .from('profiles')
          .getPublicUrl(storagePath);

      await _supabase
          .from('profiles')
          .update({'profile_url': publicUrl})
          .eq('id', user.id);

      setState(() => _avatarUrl = publicUrl);
      _showSnackBar("Profile picture updated!");
    } catch (e) {
      _showSnackBar("Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveAllChanges() async {
    try {
      setState(() => _isLoading = true);
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase.from('profiles').upsert({
        'id': user.id,
        'full_name': _nameController.text,
        'department': _deptController.text,
        'batch': _batchController.text,
        'section': _sectionController.text,
        'student_id': _studentIdController.text,
        'birthdate': _birthdateController.text,
        'blood_group': _bloodController.text,
        'phone_number': _phoneController.text,
      });

      _showSnackBar("Saved successfully!");

      // Data save hoyar por page theke ber hoye jabe
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnackBar("Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF0D47A1),
        actions: [
          _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : IconButton(
                  onPressed: _saveAllChanges,
                  icon: const Icon(Icons.check, color: Colors.white),
                ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: const BoxDecoration(
                color: Color(0xFF0D47A1),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(50),
                  bottomRight: Radius.circular(50),
                ),
              ),
              child: Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: _webImage != null
                          ? MemoryImage(_webImage!) as ImageProvider
                          : (_avatarUrl != null
                                ? NetworkImage(_avatarUrl!)
                                : null),
                      child: (_webImage == null && _avatarUrl == null)
                          ? const Icon(Icons.person, size: 60)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickAndUploadImage,
                        child: const CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.edit, color: Color(0xFF0D47A1)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildEditableField("Full Name", _nameController),
                  _buildEditableField("Department", _deptController),
                  _buildEditableField("Batch", _batchController),
                  _buildEditableField("Section", _sectionController),
                  _buildEditableField("Student ID", _studentIdController),
                  _buildEditableField("Birthdate", _birthdateController),
                  _buildEditableField("Blood Group", _bloodController),
                  _buildEditableField("Phone Number", _phoneController),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    onPressed: _saveAllChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D47A1),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      "Save Changes",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableField(String label, TextEditingController controller) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        subtitle: TextField(
          controller: controller,
          decoration: const InputDecoration(border: InputBorder.none),
        ),
        trailing: const Icon(Icons.edit, size: 18),
      ),
    );
  }
}
