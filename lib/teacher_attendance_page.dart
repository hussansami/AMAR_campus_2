import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TeacherAttendancePage extends StatefulWidget {
  final int classroomId;
  const TeacherAttendancePage({super.key, required this.classroomId});

  @override
  State<TeacherAttendancePage> createState() => _TeacherAttendancePageState();
}

class _TeacherAttendancePageState extends State<TeacherAttendancePage> {
  DateTime _selectedDate = DateTime.now();
  List<Map<String, dynamic>> _students = [];
  Map<int, String> _attendanceMap = {};
  bool _isLoading = false;
  bool _showHistory = false;
  List<Map<String, dynamic>> _historyData = [];
  List<String> _uniqueDates = [];

  @override
  void initState() {
    super.initState();
    _fetchStudents();
  }

  // স্টুডেন্ট লিস্ট নিয়ে আসা
  Future<void> _fetchStudents() async {
    final data = await Supabase.instance.client
        .from('student_classroom')
        .select('id, class_roll, name')
        .eq('classroom_id', widget.classroomId)
        .order('class_roll', ascending: true);
    setState(() => _students = List<Map<String, dynamic>>.from(data));
  }

  // হিস্ট্রি ডেটা নিয়ে আসা (পাইভট টেবিলের জন্য)
  Future<void> _fetchHistory() async {
    setState(() => _isLoading = true);
    final data = await Supabase.instance.client
        .from('attendance')
        .select('date, status, student_id, student_classroom(name, class_roll)')
        .eq('classroom_id', widget.classroomId)
        .order('date', ascending: true);

    List<Map<String, dynamic>> records = List<Map<String, dynamic>>.from(data);

    // ইউনিক ডেট বের করা কলামের জন্য
    Set<String> dateSet = {};
    for (var r in records) {
      dateSet.add(r['date']);
    }

    setState(() {
      _historyData = records;
      _uniqueDates = dateSet.toList();
      _showHistory = true;
      _isLoading = false;
    });
  }

  // অ্যাটেনডেন্স সেভ করা
  Future<void> _saveAttendance() async {
    if (_attendanceMap.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please mark attendance first!")),
      );
      return;
    }
    setState(() => _isLoading = true);
    final String dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    try {
      for (var entry in _attendanceMap.entries) {
        await Supabase.instance.client.from('attendance').upsert({
          'classroom_id': widget.classroomId,
          'student_id': entry.key,
          'date': dateStr,
          'status': entry.value,
        });
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Attendance Saved!")));
      _fetchHistory(); // সেভ হওয়ার পর হিস্ট্রি আপডেট
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // PDF ডাউনলোড (সব ডেটসহ)
  Future<void> _generatePdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                "Attendance Report - Classroom ID: ${widget.classroomId}",
              ),
            ),
            pw.Table.fromTextArray(
              headers: ['Roll', 'Name', ..._uniqueDates],
              data: _students.map((s) {
                List<String> row = [
                  s['class_roll'].toString(),
                  s['name'].toString(),
                ];
                for (var date in _uniqueDates) {
                  var record = _historyData.firstWhere(
                    (r) => r['student_id'] == s['id'] && r['date'] == date,
                    orElse: () => {},
                  );
                  row.add(
                    record['status'] == 'Present'
                        ? 'P'
                        : (record['status'] == 'Absent' ? 'A' : '-'),
                  );
                }
                return row;
              }).toList(),
            ),
          ];
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: const Text(
          "Attendance Panel",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            color: const Color(0xFF1E1E1E),
            onSelected: (val) => _generatePdf(),
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 1,
                child: Text(
                  "Download PDF Sheet",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildDateCard(),
            const SizedBox(height: 25),
            _buildStudentList(),
            const SizedBox(height: 20),
            _buildActionButtons(),
            if (_showHistory) ...[
              const SizedBox(height: 30),
              const Text(
                "Attendance History Report",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              _buildPivotTable(),
            ],
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blueAccent.withOpacity(0.2),
            Colors.purpleAccent.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Selected Date",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Text(
                DateFormat('MMM dd, yyyy').format(_selectedDate),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2024),
                lastDate: DateTime(2030),
              );
              if (picked != null) setState(() => _selectedDate = picked);
            },
            icon: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.blueAccent,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _students.length,
      itemBuilder: (ctx, i) {
        final s = _students[i];
        final int id = s['id'];
        String status = _attendanceMap[id] ?? "";

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              // Updated to a larger rectangle for long ID strings
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(8),
                ),
                constraints: BoxConstraints(
                  minWidth: 80,
                ), // Ensure minimum width
                child: Text(
                  s['class_roll'].toString(),
                  style: const TextStyle(
                    color: Colors.blueAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 14, // Slightly smaller font to fit longer text
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  s['name'] ?? "Unknown",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              _statusChip(
                "P",
                "Present",
                Colors.green,
                status == "Present",
                () => setState(() => _attendanceMap[id] = "Present"),
              ),
              const SizedBox(width: 8),
              _statusChip(
                "A",
                "Absent",
                Colors.red,
                status == "Absent",
                () => setState(() => _attendanceMap[id] = "Absent"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statusChip(
    String short,
    String label,
    Color color,
    bool isActive,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.8) : Colors.white10,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isActive ? color : Colors.transparent),
        ),
        child: Text(
          short,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white38,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: _isLoading ? null : _saveAttendance,
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    "Save Attendance Sheet",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 15),
        TextButton.icon(
          onPressed: _fetchHistory,
          icon: const Icon(
            Icons.table_chart_rounded,
            color: Colors.greenAccent,
          ),
          label: const Text(
            "View Attendance History Report",
            style: TextStyle(color: Colors.greenAccent, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildPivotTable() {
    if (_uniqueDates.isEmpty)
      return const Text(
        "No history found",
        style: TextStyle(color: Colors.white54),
      );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 20,
          columns: [
            const DataColumn(
              label: Text("Roll", style: TextStyle(color: Colors.orangeAccent)),
            ),
            const DataColumn(
              label: Text("Name", style: TextStyle(color: Colors.orangeAccent)),
            ),
            ..._uniqueDates.map(
              (date) => DataColumn(
                label: Text(
                  DateFormat('MM/dd').format(DateTime.parse(date)),
                  style: const TextStyle(color: Colors.blueAccent),
                ),
              ),
            ),
          ],
          rows: _students.map((s) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    s['class_roll'].toString(),
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                DataCell(
                  Text(
                    s['name'] ?? "",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                ..._uniqueDates.map((date) {
                  var record = _historyData.firstWhere(
                    (r) => r['student_id'] == s['id'] && r['date'] == date,
                    orElse: () => {},
                  );
                  String status = record['status'] ?? "-";
                  return DataCell(
                    Text(
                      status == "Present"
                          ? "P"
                          : (status == "Absent" ? "A" : "-"),
                      style: TextStyle(
                        color: status == "Present"
                            ? Colors.green
                            : (status == "Absent"
                                  ? Colors.red
                                  : Colors.white24),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
