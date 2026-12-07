import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'sheet_detail_screen.dart';

/// شاشة المدير: الكشوفات بانتظار الاعتماد + سجل الكشوفات السابقة.
class PendingApprovalsScreen extends StatefulWidget {
  const PendingApprovalsScreen({super.key});

  @override
  State<PendingApprovalsScreen> createState() => _PendingApprovalsScreenState();
}

class _PendingApprovalsScreenState extends State<PendingApprovalsScreen> {
  final _db = AppState.instance.db;
  List<AttendanceSheet> _pending = [];
  List<AttendanceSheet> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _pending = await _db.getSheetsByStatus(SheetStatus.pending);
    _history = await _db.getSheetsByStatus(SheetStatus.approved);
    _history.addAll(await _db.getSheetsByStatus(SheetStatus.rejected));
    _history.sort((a, b) => b.date.compareTo(a.date));
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('اعتماد التحضير'),
          bottom: const TabBar(tabs: [
            Tab(text: '🟠 بانتظار الاعتماد'),
            Tab(text: '📋 سجل الكشوفات'),
          ]),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _sheetList(_pending,
                      emptyMsg: 'لا توجد كشوفات بانتظار الاعتماد'),
                  _historyList(),
                ],
              ),
      ),
    );
  }

  Future<void> _deleteOne(AttendanceSheet sheet) async {
    if (!AppState.instance.isAdmin) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الكشف'),
        content: Text('هل تريد حذف كشف ${sheet.date} نهائياً؟ سيتم حذف تفاصيل الحضور التابعة له.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await _db.deleteSheet(sheet.id);
    await AppState.instance.logAction('حذف كشف من سجل الكشوفات', sheet.date);
    await _load();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حذف الكشف بنجاح')),
    );
  }

  Future<void> _deleteHistory() async {
    if (!AppState.instance.isAdmin || _history.isEmpty) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف سجل الكشوفات'),
        content: Text('سيتم حذف جميع الكشوفات السابقة المعتمدة والمرفوضة وعددها ${_history.length}، مع تفاصيل الحضور التابعة لها. لا يمكن التراجع عن الحذف. الكشوفات المعلقة لن تتأثر.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton.tonal(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف السجل بالكامل')),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final deleted = await _db.deleteHistoricalSheets();
    await AppState.instance.logAction('حذف سجل الكشوفات السابقة', 'عدد الكشوفات: $deleted');
    await _load();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم حذف $deleted كشف من السجل')),
    );
  }

  Widget _historyList() {
    if (_history.isEmpty) {
      return const Center(child: Text('لا توجد كشوفات سابقة'));
    }
    return Column(
      children: [
        if (AppState.instance.isAdmin)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: _deleteHistory,
                icon: const Icon(Icons.delete_sweep),
                label: const Text('حذف سجل الكشوفات بالكامل'),
              ),
            ),
          ),
        Expanded(child: _sheetList(_history, emptyMsg: 'لا توجد كشوفات سابقة', allowDelete: AppState.instance.isAdmin)),
      ],
    );
  }

  Widget _sheetList(List<AttendanceSheet> sheets, {required String emptyMsg, bool allowDelete = false}) {
    if (sheets.isEmpty) {
      return Center(child: Text(emptyMsg));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: sheets.length,
        itemBuilder: (context, i) {
          final s = sheets[i];
          return Card(
            child: FutureBuilder<Map<String, int>>(
              future: _db.sheetStats(s.id),
              builder: (context, snap) {
                final st = snap.data ?? {};
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: s.status == SheetStatus.pending
                        ? Colors.orange
                        : s.status == SheetStatus.approved
                            ? Colors.green
                            : Colors.red,
                    child: Icon(
                        s.status == SheetStatus.pending
                            ? Icons.pending
                            : s.status == SheetStatus.approved
                                ? Icons.check
                                : Icons.close,
                        color: Colors.white),
                  ),
                  title: Text('${s.dayName} – ${s.date}'),
                  subtitle: Text(
                      'سجّله: ${s.recordedBy ?? '—'} | حاضر ${st[AttStatus.present] ?? 0} – غائب ${st[AttStatus.absent] ?? 0} – متأخر ${st[AttStatus.late] ?? 0}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (allowDelete)
                        IconButton(
                          tooltip: 'حذف الكشف',
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _deleteOne(s),
                        ),
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SheetDetailScreen(sheetId: s.id),
                      ),
                    );
                    _load();
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
