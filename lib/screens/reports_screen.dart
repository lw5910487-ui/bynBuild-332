import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../pdf/report_pdf.dart';
import '../state/app_state.dart';

/// شاشة التقارير الشهرية PDF.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _db = DatabaseHelper.instance;
  List<Department> _departments = [];
  Department? _selectedDep;
  Level? _selectedLevel;
  List<Level> _levels = [];
  String _month = DateFormat('yyyy-MM').format(DateTime.now());
  bool _busy = false;
  String? _lastReportPath;
  String? _lastReportName;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _departments = await _db.getDepartments();
    if (_departments.isNotEmpty) {
      _selectedDep = _departments.first;
      await _loadLevels();
    } else if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadLevels() async {
    _levels = await _db.getLevels(_selectedDep!.id);
    _selectedLevel = _levels.isNotEmpty ? _levels.first : null;
    if (mounted) setState(() {});
  }

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2023),
      lastDate: DateTime(2040),
      helpText: 'اختر أي يوم من الشهر المطلوب',
    );
    if (picked != null) {
      setState(() => _month = DateFormat('yyyy-MM').format(picked));
    }
  }

  Future<void> _run(Future<String> Function() job, String label) async {
    setState(() {
      _busy = true;
      _lastReportPath = null;
      _lastReportName = null;
    });
    try {
      final path = await job();
      _lastReportPath = path;
      _lastReportName = path.split(Platform.pathSeparator).last;
      await AppState.instance.logAction(label, '$_month – $path');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم إنشاء التقرير بنجاح. يمكنك الآن حفظه أو مشاركته.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveLastReport() async {
    final path = _lastReportPath;
    if (path == null) return;
    try {
      final source = File(path);
      if (!await source.exists()) {
        throw Exception('ملف التقرير غير موجود في مساحة التخزين');
      }
      final bytes = await source.readAsBytes();
      if (bytes.isEmpty) throw Exception('ملف التقرير فارغ');
      final saved = await FilePicker.platform.saveFile(
        dialogTitle: 'اختر مكان حفظ تقرير PDF',
        fileName: _lastReportName ?? 'student_report.pdf',
        bytes: bytes,
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (!mounted) return;
      if (saved == null) {
        // بعض إصدارات أندرويد لا تعرض نافذة اختيار مكان الحفظ؛ نفتح
        // نافذة المشاركة ليختار المستخدم تطبيق الملفات أو Drive للحفظ.
        await Share.shareXFiles(
          [XFile(path, mimeType: 'application/pdf', name: _lastReportName ?? 'report.pdf')],
          text: 'احفظ تقرير شؤون الطلاب PDF على جهازك',
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اختر «حفظ إلى الملفات» أو تطبيقاً مناسباً من نافذة المشاركة.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم حفظ ملف PDF في المكان الذي اخترته')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر حفظ التقرير: $e')),
        );
      }
    }
  }

  Future<void> _shareLastReport() async {
    final path = _lastReportPath;
    if (path == null) return;
    try {
      await Share.shareXFiles([XFile(path)], text: 'تقرير شؤون الطلاب');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذرت مشاركة التقرير: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel =
        DateFormat('MMMM y', 'ar').format(DateTime.parse('$_month-01'));
    return Scaffold(
      appBar: AppBar(title: const Text('التقارير الشهرية PDF')),
      body: _busy
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_month, size: 32),
                    title: Text('الشهر المحدد: $monthLabel'),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: _pickMonth,
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<Department>(
                  value: _selectedDep,
                  decoration: const InputDecoration(labelText: 'القسم'),
                  items: [
                    for (final d in _departments)
                      DropdownMenuItem(value: d, child: Text(d.name)),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _selectedDep = v);
                    _loadLevels();
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<Level>(
                  value: _selectedLevel,
                  decoration: const InputDecoration(labelText: 'المستوى'),
                  items: [
                    for (final l in _levels)
                      DropdownMenuItem(value: l, child: Text(l.name)),
                  ],
                  onChanged: (v) => setState(() => _selectedLevel = v),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text(
                      'تقرير شهري لكل طالب في المستوى (صفحة لكل طالب)'),
                  onPressed: (_selectedDep == null || _selectedLevel == null)
                      ? null
                      : () => _run(
                            () => ReportPdfGenerator.generateLevelMonthlyReport(
                              department: _selectedDep!,
                              level: _selectedLevel!,
                              month: _month,
                            ),
                            'إنشاء تقرير شهري للمستوى',
                          ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.summarize),
                  label: const Text('تقرير شامل للقسم'),
                  onPressed: _selectedDep == null
                      ? null
                      : () => _run(
                            () => ReportPdfGenerator.generateSummaryReport(
                              month: _month,
                              department: _selectedDep,
                            ),
                            'إنشاء تقرير شامل للقسم',
                          ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.account_balance),
                  label: const Text('تقرير شامل لكامل المعهد'),
                  onPressed: () => _run(
                    () =>
                        ReportPdfGenerator.generateSummaryReport(month: _month),
                    'إنشاء تقرير شامل للمعهد',
                  ),
                ),
                if (_lastReportPath != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(children: [
                            Icon(Icons.check_circle, color: Colors.green),
                            SizedBox(width: 8),
                            Expanded(child: Text('التقرير جاهز', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                          ]),
                          const SizedBox(height: 6),
                          Text(_lastReportName ?? 'ملف PDF'),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _saveLastReport,
                            icon: const Icon(Icons.download),
                            label: const Text('حفظ / تحميل PDF على الجهاز'),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _shareLastReport,
                            icon: const Icon(Icons.share),
                            label: const Text('مشاركة التقرير'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (AppState.instance.isAdmin)
                  Card(
                    color: Colors.green.shade50,
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                          '💼 بعد إنشاء التقارير يستطيع المدير مراجعتها واعتمادها وإرسالها للأساتذة ومدير المعهد. يتم حفظ جميع العمليات في سجل العمليات.'),
                    ),
                  ),
              ],
            ),
    );
  }
}
