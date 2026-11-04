import 'package:flutter/material.dart';
import '../models/milestone.dart';
import '../theme.dart';
import '../utils/format.dart';

// Screen 10: Progress Report (wireframe 6). PDF export itself comes in Assignment 3.
class ProgressReportScreen extends StatelessWidget {
  final List<Milestone> milestones;
  const ProgressReportScreen({super.key, required this.milestones});

  void _comingSoon(BuildContext context, String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$what will be added in Assignment 3')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final done = milestones.where((m) => m.status == MilestoneStatus.done).length;
    final total = milestones.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress Report')),
      body: SafeArea(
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
                  ...milestones.map((m) => _row([
                        m.title,
                        statusLabel(m.status),
                        reviewLabel(m.review),
                      ])),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
              ElevatedButton(
                onPressed: () => _comingSoon(context, 'PDF generation'),
                child: const Text('GENERATE PDF'),
              ),
              const SizedBox(height: AppSpacing.m),
              OutlinedButton(
                onPressed: () => _comingSoon(context, 'Share / print'),
                child: const Text('SHARE / PRINT'),
              ),
            ],
          ),
        ),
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
