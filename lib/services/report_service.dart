import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/group.dart';
import '../models/milestone.dart';
import '../utils/format.dart';

// Builds the progress report of a group as a PDF (pdf package).
Future<Uint8List> buildReportPdf(GroupInfo group, List<Milestone> ms) async {
  final doc = pw.Document();
  final done = ms.where((m) => m.status == MilestoneStatus.done).length;
  final approved = ms.where((m) => m.review == ReviewStatus.approved).length;

  pw.Widget cell(String t, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(t,
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      );

  pw.TableRow row(List<String> c, {bool header = false}) => pw.TableRow(
        decoration:
            header ? const pw.BoxDecoration(color: PdfColors.blue100) : null,
        children: c.map((t) => cell(t, bold: header)).toList(),
      );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Text('Indus FYP Tracker - Progress Report',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.Text('Group: ${group.name}'),
        pw.Text('Members: ${group.memberEmails.join(', ')}'),
        pw.Text('Supervisor: ${group.supervisorEmail}'),
        pw.Text('Date: ${formatDate(DateTime.now())}'),
        pw.SizedBox(height: 10),
        pw.Text('$done of ${ms.length} milestones completed, '
            '$approved approved by the supervisor.'),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey700),
          columnWidths: const {
            0: pw.FlexColumnWidth(3),
            1: pw.FlexColumnWidth(1.6),
            2: pw.FlexColumnWidth(1.5),
            3: pw.FlexColumnWidth(1.4),
            4: pw.FlexColumnWidth(2.6),
          },
          children: [
            row(['Milestone', 'Due date', 'Status', 'Review', 'Comment'],
                header: true),
            ...ms.map((m) => row([
                  m.title,
                  formatDate(m.dueDate),
                  statusLabel(m.status),
                  reviewLabel(m.review),
                  m.comment.isEmpty ? '-' : m.comment,
                ])),
          ],
        ),
      ],
    ),
  );
  return doc.save();
}
