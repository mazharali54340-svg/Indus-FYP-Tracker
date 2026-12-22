import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
      expect(Validators.password('12345'),
          'Password must be at least 6 characters');
      expect(Validators.password('123456'), isNull);
    });

    test('optional email may be empty', () {
      expect(Validators.optionalEmail(''), isNull);
      expect(Validators.optionalEmail('bad'), 'Enter a valid email address');
    });
  });

  group('Login screen', () {
    testWidgets('empty form shows validation errors', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.tap(find.text('LOGIN'));
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('valid student login opens Student Home', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.enterText(
          find.byType(TextFormField).at(0), 'student@indus.edu.pk');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.tap(find.text('LOGIN'));
      await tester.pumpAndSettle();
      expect(find.text('My FYP Group'), findsOneWidget);
    });
  });

  group('Create group screen', () {
    testWidgets('empty form shows required errors', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CreateGroupScreen()));
      await tester.tap(find.text('CREATE GROUP'));
      await tester.pump();
      expect(find.text('Project name is required'), findsOneWidget);
    });
  });
}
