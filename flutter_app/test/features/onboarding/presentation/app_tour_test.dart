import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_study_app/core/theme/app_theme.dart';
import 'package:social_study_app/features/onboarding/presentation/app_tour_sheet.dart';
import 'package:social_study_app/shared/services/session_persistence_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SessionPersistenceService.init();
  });

  group('SessionPersistenceService App Tour', () {
    test('defaults to false for new user, and updates to true when marked',
        () async {
      expect(SessionPersistenceService.instance.hasSeenAppTourSync('user_123'),
          isFalse);

      await SessionPersistenceService.instance
          .setAppTourSeen('user_123', seen: true);
      expect(SessionPersistenceService.instance.hasSeenAppTourSync('user_123'),
          isTrue);

      // Other users remain false
      expect(
          SessionPersistenceService.instance.hasSeenAppTourSync('other_user'),
          isFalse);
    });
  });

  group('AppTourSheet Widget', () {
    testWidgets('renders step 1 with Workspace Switcher title and skip button',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AppTourSheet(userId: 'test_user'),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Workspace Switcher'), findsOneWidget);
      expect(find.text('1 of 10'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('tapping Skip marks tour as seen', (tester) async {
      bool completed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppTourSheet(
              userId: 'test_user_skip',
              onComplete: () => completed = true,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));

      expect(
          SessionPersistenceService.instance
              .hasSeenAppTourSync('test_user_skip'),
          isFalse);

      await tester.tap(find.text('Skip'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(
          SessionPersistenceService.instance
              .hasSeenAppTourSync('test_user_skip'),
          isTrue);
      expect(completed, isTrue);
    });

    testWidgets('tapping Next advances through all 10 steps to Got It',
        (tester) async {
      bool completed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppTourSheet(
              userId: 'test_user_flow',
              onComplete: () => completed = true,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));

      const titles = [
        'Workspace Switcher',
        'Session Formats',
        'Start Study Session',
        'Manage Study Materials',
        'Weekly Progress & Streaks',
        'Recent Activity & History',
        'Study Sessions Tab',
        'Active Recall Flashcards',
        'Progress & Mastery Analytics',
        'Profile & Settings',
      ];
      for (var index = 0; index < titles.length; index++) {
        expect(find.text(titles[index]), findsOneWidget);
        expect(find.text('${index + 1} of ${titles.length}'), findsOneWidget);
        if (index < titles.length - 1) {
          await tester.tap(find.text('Next'));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }
      expect(find.text('Got It'), findsOneWidget);

      // Tap Got It -> completes and marks seen
      await tester.tap(find.text('Got It'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
          SessionPersistenceService.instance
              .hasSeenAppTourSync('test_user_flow'),
          isTrue);
      expect(completed, isTrue);
    });
  });
}
