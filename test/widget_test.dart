import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fyp_tracker_ui/models/group.dart';
import 'package:fyp_tracker_ui/models/milestone.dart';
import 'package:fyp_tracker_ui/services/report_service.dart';
import 'package:fyp_tracker_ui/screens/create_group_screen.dart';
import 'package:fyp_tracker_ui/screens/login_screen.dart';
import 'package:fyp_tracker_ui/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email accepts valid and rejects invalid', () {
      expect(Validators.email('student@indus.edu.pk'), isNull);
      expect(Validators.email('abc'), 'Enter a valid email address');
      expect(Validators.email(''), 'Email is required');
    });

    test('password needs at least 6 characters', () {
      expect(Validators.password('12345'), 'Password must be at least 6 characters');
      expect(Validators.password('123456'), isNull);
    });

    test('optional email may be empty', () {
      expect(Validators.optionalEmail(''), isNull);
      expect(Validators.optionalEmail('bad'), 'Enter a valid email address');
    });

    test('proof link must be a web link', () {
      expect(Validators.optionalUrl(''), isNull);
      expect(Validators.optionalUrl('https://drive.google.com/file/d/1'), isNull);
      expect(Validators.optionalUrl('my file.pdf'),
          'Enter a valid link starting with http:// or https://');
    });
  });

  group('Milestone due status', () {
    test('past date is overdue', () {
      final m = Milestone(
        title: 'x',
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
      );
      expect(m.dueStatus, DueStatus.overdue);
    });

    test('done milestone is completed', () {
      final m = Milestone(
        title: 'x',
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
        status: MilestoneStatus.done,
      );
      expect(m.dueStatus, DueStatus.completed);
    });

    test('date far ahead is upcoming', () {
      final m = Milestone(
        title: 'x',
        dueDate: DateTime.now().add(const Duration(days: 20)),
      );
      expect(m.dueStatus, DueStatus.upcoming);
    });
  });

  group('Forms', () {
    testWidgets('empty login shows both errors', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.tap(find.text('LOGIN'));
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('empty create group form shows errors', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CreateGroupScreen()));
      await tester.tap(find.text('CREATE GROUP'));
      await tester.pump();
      expect(find.text('Project name is required'), findsOneWidget);
    });
  });

  group('PDF report', () {
    const g = GroupInfo(
      name: 'Test Group',
      memberEmails: ['a@indus.edu.pk'],
      supervisorEmail: 's@indus.edu.pk',
    );

    test('report with milestones is a valid PDF file', () async {
      final bytes = await buildReportPdf(g, [
        Milestone(title: 'SRS', dueDate: DateTime(2026, 12, 25)),
        Milestone(
            title: 'Design',
            dueDate: DateTime(2026, 12, 30),
            status: MilestoneStatus.done,
            review: ReviewStatus.approved),
      ]);
      expect(bytes.length, greaterThan(500));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('report with no milestones is still created', () async {
      final bytes = await buildReportPdf(g, []);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
