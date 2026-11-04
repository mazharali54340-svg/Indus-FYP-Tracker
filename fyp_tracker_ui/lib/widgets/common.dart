import 'package:flutter/material.dart';
import '../models/milestone.dart';
import '../theme.dart';

// Reusable text field (EditText equivalent) with the same look on every screen.
class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType keyboardType;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

// Small coloured label (Upcoming / Due Soon / Overdue / Approved ...).
class Pill extends StatelessWidget {
  final String label;
  final Color color;
  const Pill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

class DuePill extends StatelessWidget {
  final DueStatus status;
  const DuePill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case DueStatus.upcoming:
        return const Pill(label: 'Upcoming', color: AppColors.upcoming);
      case DueStatus.dueSoon:
        return const Pill(label: 'Due Soon', color: AppColors.dueSoon);
      case DueStatus.overdue:
        return const Pill(label: 'Overdue', color: AppColors.overdue);
      case DueStatus.completed:
        return const Pill(label: 'Completed', color: AppColors.completed);
    }
  }
}

class ReviewPill extends StatelessWidget {
  final ReviewStatus status;
  const ReviewPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ReviewStatus.pending:
        return const Pill(label: 'Pending', color: AppColors.dueSoon);
      case ReviewStatus.approved:
        return const Pill(label: 'Approved', color: AppColors.upcoming);
      case ReviewStatus.rejected:
        return const Pill(label: 'Rejected', color: AppColors.overdue);
    }
  }
}
