import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:novopharma/models/quiz.dart';
import 'package:novopharma/models/quiz_granted_points.dart';

class QuizService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'quizzes';

  Future<List<Quiz>> getAllQuizzes() async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();
      final List<Quiz> quizzes = querySnapshot.docs
          .map((doc) => Quiz.fromFirestore(doc))
          .toList();
      return quizzes;
    } catch (e) {
      print('Error fetching quizzes: $e');
      return [];
    }
  }

  Future<Quiz?> getWeeklyQuiz() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('type', isEqualTo: 'weekly')
          .where('active', isEqualTo: true)
          .limit(1)
          .get();
      if (querySnapshot.docs.isNotEmpty) {
        return Quiz.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error fetching weekly quiz: $e');
      return null;
    }
  }

  Future<Quiz?> getQuizById(String quizId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(quizId).get();
      if (doc.exists) {
        return Quiz.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error fetching quiz by id: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getLastUserAttempt(
    String userId,
    String quizId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('quizAttempts')
          .where('quizId', isEqualTo: quizId)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final data = querySnapshot.docs.first.data();
        data['id'] = querySnapshot.docs.first.id;
        return data;
      }
      return null;
    } catch (e) {
      print('Error getting last user attempt: $e');
      return null;
    }
  }

  /// Records the attempt and credits its points together, and returns the
  /// attempt. Offline, a commit only completes once the connection is back:
  /// after [commitTimeout] the write stays queued and the attempt is returned
  /// anyway.
  Future<DocumentReference<Map<String, dynamic>>> submitQuiz(
    String userId,
    String quizId,
    int score,
    int pointsEarned, {
    Map<int, List<int>>? selectedAnswers,
    Duration commitTimeout = const Duration(seconds: 10),
  }) async {
    try {
      final Map<String, dynamic> attemptData = {
        'quizId': quizId,
        'score': score,
        'pointsEarned': pointsEarned,
        'timestamp': FieldValue.serverTimestamp(),
      };

      if (selectedAnswers != null) {
        final Map<String, dynamic> formattedAnswers = {};
        selectedAnswers.forEach((key, value) {
          formattedAnswers[key.toString()] = value;
        });
        attemptData['selectedAnswers'] = formattedAnswers;
      }

      // One batch: the server caps the points when the attempt is created and
      // takes the excess back, so the credit must never be missing.
      final userRef = _firestore.collection('users').doc(userId);
      final attemptRef = userRef.collection('quizAttempts').doc();
      final batch = _firestore.batch()
        ..set(attemptRef, attemptData)
        ..update(userRef, {'points': FieldValue.increment(pointsEarned)});
      try {
        await batch.commit().timeout(commitTimeout);
      } on TimeoutException {
        // Queued until the connection is back.
      }
      return attemptRef;
    } catch (e) {
      print('Error submitting quiz: $e');
      rethrow;
    }
  }

  /// The points of an attempt as the server settles them.
  Stream<QuizGrantedPoints> watchGrantedPoints(
    DocumentReference<Map<String, dynamic>> attemptRef,
  ) {
    // Metadata changes tell when the attempt itself has reached the server.
    return attemptRef
        .snapshots(includeMetadataChanges: true)
        .map(
          (snapshot) => QuizGrantedPoints.fromAttempt(
            snapshot.data(),
            isOnServer:
                !snapshot.metadata.hasPendingWrites &&
                !snapshot.metadata.isFromCache,
          ),
        );
  }

  Future<int> getUserAttemptCount(String userId, String quizId) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('quizAttempts')
          .where('quizId', isEqualTo: quizId)
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      print('Error getting user attempt count: $e');
      return 0; // Return 0 on error to prevent blocking the quiz
    }
  }
}
