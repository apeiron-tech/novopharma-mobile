import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novopharma/generated/l10n/app_localizations.dart';
import 'package:novopharma/models/quiz.dart';
import 'package:novopharma/models/quiz_granted_points.dart';
import 'package:novopharma/screens/quiz_results_screen.dart';

void main() {
  group('QuizGrantedPoints.fromAttempt', () {
    test('is unknown while the attempt is not on the server', () {
      final granted = QuizGrantedPoints.fromAttempt({
        'pointsEarned': 50,
      }, isOnServer: false);
      expect(granted.points, isNull);
      expect(granted.isFinal, isFalse);
      expect(
        QuizGrantedPoints.fromAttempt(null, isOnServer: true).points,
        isNull,
      );
    });

    test('is known but not final before the cap is applied', () {
      final granted = QuizGrantedPoints.fromAttempt({
        'pointsEarned': 50,
      }, isOnServer: true);
      expect(granted.points, 50);
      expect(granted.isFinal, isFalse);
      expect(granted.isCapped, isFalse);
    });

    test('is capped only when fewer points were granted than asked for', () {
      QuizGrantedPoints applied(int points) => QuizGrantedPoints.fromAttempt({
        'pointsEarned': points,
        'pointsBeforeCap': 50,
        'quizCapAppliedAt': DateTime(2026, 12, 2),
      }, isOnServer: true);
      expect(applied(50).isFinal, isTrue);
      expect(applied(50).isCapped, isFalse);
      expect(applied(0).isCapped, isTrue);
    });
  });

  group('QuizResultsScreen', () {
    Future<StreamController<QuizGrantedPoints>> open(
      WidgetTester tester, {
      bool watch = true,
      int pointsEarned = 50,
      String locale = 'fr',
    }) async {
      final controller = StreamController<QuizGrantedPoints>();
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuizResultsScreen(
            quiz: Quiz(
              id: 'q',
              title: 'Quiz',
              active: true,
              attemptLimit: 1,
              points: pointsEarned,
              quizTimeLimitSeconds: 60,
              startDate: DateTime.now(),
              endDate: DateTime.now().add(const Duration(days: 1)),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              questions: const [],
              minCorrectAnswersToWin: 1,
            ),
            selectedAnswers: const {},
            totalQuestions: 1,
            correctAnswers: 1,
            pointsEarned: pointsEarned,
            grantedPoints: watch ? controller.stream : null,
          ),
        ),
      );
      await tester.pump();
      return controller;
    }

    Future<void> close(WidgetTester tester) =>
        tester.pumpWidget(const SizedBox());

    testWidgets('waits for the server, then explains the cap', (tester) async {
      final controller = await open(tester, locale: 'fr');
      expect(find.text('Calcul de vos points…'), findsOneWidget);

      controller.add(const QuizGrantedPoints(points: 50));
      await tester.pump();
      expect(find.text('Calcul de vos points…'), findsOneWidget);

      controller.add(
        const QuizGrantedPoints(points: 20, pointsBeforeCap: 50, isFinal: true),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Bravo, vous avez gagné 20 points au quiz !'), findsOneWidget);
      expect(find.textContaining('20 points sur 50'), findsOneWidget);
      await close(tester);
    });

    testWidgets('shows the credited points if the cap never comes', (
      tester,
    ) async {
      final controller = await open(tester);
      controller.add(const QuizGrantedPoints(points: 50));
      await tester.pump(const Duration(seconds: 10));
      await tester.pump();
      expect(find.text('Bravo, vous avez gagné 50 points au quiz !'), findsOneWidget);
      expect(find.textContaining('Plafond'), findsNothing);
      await close(tester);
    });

    testWidgets('stays neutral offline', (tester) async {
      final controller = await open(tester);
      controller.add(const QuizGrantedPoints());
      await tester.pump(const Duration(seconds: 10));
      await tester.pump();
      expect(find.text('Points en attente de confirmation'), findsOneWidget);
      await close(tester);
    });

    testWidgets('does not wait without points', (tester) async {
      await open(tester, watch: false, pointsEarned: 0);
      expect(find.text('Aucun point gagné sur ce quiz'), findsOneWidget);
      await close(tester);
    });
  });
}
