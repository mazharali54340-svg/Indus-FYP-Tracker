import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import '../services/report_service.dart';
import '../models/group.dart';
import '../models/milestone.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';
import '../utils/format.dart';

// Progress Report: counts and table built from the group's milestones in Firestore.
class ProgressReportScreen extends StatefulWidget {
  final GroupInfo group;
  const ProgressReportScreen({super.key, required this.group});

  @override
  State<ProgressReportScreen> createState() => _ProgressReportScreenState();
}

class _ProgressReportScreenState extends State<ProgressReportScreen> {
  late final Stream<List<Milestone>> _stream;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _stream = DbService.milestones(widget.group.id);
  }

  void _say(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Builds the PDF. share = false opens the preview (print / save), true opens the share sheet.
  Future<void> _pdf(List<Milestone> ms, {required bool share}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await buildReportPdf(widget.group, ms);
      if (share) {
        await Printing.sharePdf(bytes: bytes, filename: 'fyp_progress_report.pdf');
      } else {
        await Printing.layoutPdf(
          onLayout: (format) async => bytes,
          name: 'fyp_progress_report.pdf',
        );
      }
    } catch (e) {
      if (mounted) _say('Could not create the PDF: ${errorText(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _reportText(List<Milestone> ms) {
    final lines = ms.map((m) =>
        '${m.title} | ${statusLabel(m.status)} | ${reviewLabel(m.review)}');
    return 'Progress report: ${widget.group.name}\n${lines.join('\n')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress Report')),
      body: StreamBuilder<List<Milestone>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Text(errorText(snap.error!), textAlign: TextAlign.center),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final ms = snap.data!;
          final done = ms.where((m) => m.status == MilestoneStatus.done).length;
          final total = ms.length;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('$done of $total milestones completed',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.s),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 8,
                    color: AppColors.navy,
                    backgroundColor: AppColors.lightBlue,
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Table(
                    border: TableBorder.all(color: Colors.black38),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(1.3),
                      2: FlexColumnWidth(1.3),
                    },
                    children: [
                      _row(['Milestone', 'Status', 'Review'], header: true),
                      ...ms.map((m) => _row([
                            m.title,
                            statusLabel(m.status),
                            reviewLabel(m.review),
                          ])),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.l),
                  ElevatedButton(
                    onPressed: _busy ? null : () => _pdf(ms, share: false),
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('GENERATE PDF'),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  OutlinedButton(
                    onPressed: _busy ? null : () => _pdf(ms, share: true),
                    child: const Text('SHARE PDF'),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  OutlinedButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _reportText(ms)));
                      if (!mounted) return;
                      _say('Report copied to clipboard');
                    },
                    child: const Text('COPY REPORT TEXT'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  TableRow _row(List<String> cells, {bool header = false}) {
    return TableRow(
      decoration: BoxDecoration(color: header ? AppColors.lightBlue : null),
      children: cells
          .map((c) => Padding(
                padding: const EdgeInsets.all(AppSpacing.s),
                child: Text(
                  c,
                  style: TextStyle(
                      fontWeight: header ? FontWeight.bold : FontWeight.normal),
                ),
              ))
          .toList(),
    );
  }
}
