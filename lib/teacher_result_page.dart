import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TeacherResultPage extends StatefulWidget {
  final int classroomId;
  const TeacherResultPage({super.key, required this.classroomId});

  @override
  State<TeacherResultPage> createState() => _TeacherResultPageState();
}

class _TeacherResultPageState extends State<TeacherResultPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _exams = [];
  Map<String, Map<int, TextEditingController>> _controllers = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final students = await _supabase
        .from('student_classroom')
        .select('*')
        .eq('classroom_id', widget.classroomId)
        .order('class_roll');

    final exams = await _supabase
        .from('exam')
        .select('*')
        .eq('classroom_id', widget.classroomId)
        .order('id');

    final marksResponse = await _supabase.from('student_marks').select('*');

    Map<String, Map<int, TextEditingController>> newControllers = {};
    for (var s in students) {
      String sId = s['student_id'].toString();
      newControllers[sId] = {};
      for (var e in exams) {
        int eId = e['id'];
        var mark = marksResponse.firstWhere(
          (m) => m['student_id'].toString() == sId && m['exam_id'] == eId,
          orElse: () => {'marks': 0},
        );
        newControllers[sId]![eId] = TextEditingController(
          text: mark['marks']?.toString() ?? "0",
        );
      }
    }

    if (mounted) {
      setState(() {
        _students = List<Map<String, dynamic>>.from(students);
        _exams = List<Map<String, dynamic>>.from(exams);
        _controllers = newControllers;
      });
    }
  }

  Future<void> _saveMark(String sId, int eId, String val) async {
    try {
      int marks = int.tryParse(val) ?? 0;
      await _supabase.from('student_marks').upsert({
        'student_id': sId,
        'exam_id': eId,
        'marks': marks,
      }, onConflict: 'student_id,exam_id');
      debugPrint("Save successful for student $sId, Marks: $marks");
    } catch (e) {
      debugPrint("Data Entry Error: $e");
    }
  }

  Future<void> _addNewExam() async {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("New Exam"),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await _supabase.from('exam').insert({
                  'classroom_id': widget.classroomId,
                  'exam_name': controller.text,
                });
                _loadData();
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> _editColumn(int examId, String currentName) async {
    TextEditingController controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit/Delete Exam"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () async {
              await _supabase.from('exam').delete().eq('id', examId);
              _loadData();
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _supabase
                  .from('exam')
                  .update({'exam_name': controller.text})
                  .eq('id', examId);
              _loadData();
              Navigator.pop(context);
            },
            child: const Text("Rename"),
          ),
        ],
      ),
    );
  }

  Future<void> _generatePdf() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Table.fromTextArray(
          headers: ['Roll', 'Name', ..._exams.map((e) => e['exam_name'] ?? '')],
          data: _students
              .map(
                (s) => [
                  s['class_roll'].toString(),
                  s['name'] ?? '',
                  ..._exams.map(
                    (e) =>
                        _controllers[s['student_id'].toString()]?[e['id']]
                            ?.text ??
                        "0",
                  ),
                ],
              )
              .toList(),
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          "Class Results",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (v) => _generatePdf(),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'pdf', child: Text("Download PDF")),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              const DataColumn(
                label: Text(
                  'Roll',
                  style: TextStyle(color: Colors.greenAccent),
                ),
              ),
              const DataColumn(
                label: Text(
                  'Name',
                  style: TextStyle(color: Colors.greenAccent),
                ),
              ),
              ..._exams.map(
                (e) => DataColumn(
                  label: InkWell(
                    onDoubleTap: () =>
                        _editColumn(e['id'], e['exam_name'] ?? ''),
                    child: Text(
                      e['exam_name'] ?? '',
                      style: const TextStyle(color: Colors.greenAccent),
                    ),
                  ),
                ),
              ),
              DataColumn(
                label: IconButton(
                  icon: const Icon(Icons.add, color: Colors.greenAccent),
                  onPressed: _addNewExam,
                ),
              ),
            ],
            rows: _students.map((s) {
              final sId = s['student_id'].toString();
              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      s['class_roll']?.toString() ?? '',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataCell(
                    Text(
                      s['name'] ?? '',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  ..._exams.map(
                    (e) => DataCell(
                      SizedBox(
                        width: 60,
                        child: TextField(
                          controller: _controllers[sId]?[e['id']],
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          onSubmitted: (v) => _saveMark(sId, e['id'], v),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const DataCell(Text("")),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
