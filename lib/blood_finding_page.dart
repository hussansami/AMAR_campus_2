import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BloodFindingPage extends StatefulWidget {
  const BloodFindingPage({super.key});

  @override
  State<BloodFindingPage> createState() => _BloodFindingPageState();
}

class _BloodFindingPageState extends State<BloodFindingPage> {
  final _supabase = Supabase.instance.client;
  String selectedGroup = 'All';
  final List<String> bloodGroups = [
    'All',
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  Future<void> _updateBloodInfo() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    String? selectedBGroup;
    final TextEditingController locationCtrl = TextEditingController();
    final TextEditingController contactCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xff111827),
        title: const Text(
          "Update My Info",
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              dropdownColor: const Color(0xff111827),
              style: const TextStyle(color: Colors.white),
              items: bloodGroups
                  .where((e) => e != 'All')
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (val) => selectedBGroup = val,
              decoration: const InputDecoration(
                labelText: "Blood Group",
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            TextField(
              controller: locationCtrl,
              decoration: const InputDecoration(
                labelText: "Location",
                labelStyle: TextStyle(color: Colors.grey),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: contactCtrl,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                labelStyle: TextStyle(color: Colors.grey),
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              await _supabase.from('blood_donors').upsert({
                'student_id': user.id,
                'blood_group': selectedBGroup,
                'location': locationCtrl.text,
                'contact_number': contactCtrl.text,
              });
              Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      appBar: AppBar(
        title: const Text(
          'Blood Loop',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: _updateBloodInfo,
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        // এখানে .select() সরিয়ে শুধুমাত্র .stream() রাখা হয়েছে
        stream: _supabase.from('blood_donors').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            );

          final donors = snapshot.data!;
          final filtered = selectedGroup == 'All'
              ? donors
              : donors.where((d) => d['blood_group'] == selectedGroup).toList();

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: bloodGroups.map((group) {
                    bool isSelected = selectedGroup == group;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(group),
                        selected: isSelected,
                        onSelected: (val) =>
                            setState(() => selectedGroup = group),
                        selectedColor: Colors.redAccent,
                        backgroundColor: Colors.white10,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final d = filtered[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.redAccent.withOpacity(0.2),
                            radius: 25,
                            child: Text(
                              d['blood_group'] ?? '?',
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Donor",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  "${d['location'] ?? 'No Location'} • ${d['contact_number'] ?? 'No Contact'}",
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.call, color: Colors.greenAccent),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
