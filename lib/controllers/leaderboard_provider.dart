import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:novopharma/services/leaderboard_service.dart';

class LeaderboardProvider with ChangeNotifier {
  final LeaderboardService _leaderboardService = LeaderboardService();

  /// Rows revealed at a time while scrolling.
  static const int _pageSize = 100;

  /// The whole ranking of the category, already ordered and numbered.
  List<Map<String, dynamic>> _allUsers = [];
  int _visibleCount = 0;

  /// The part of the ranking shown so far.
  List<Map<String, dynamic>> _leaderboardData = [];
  List<Map<String, dynamic>> get leaderboardData => _leaderboardData;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // The ranking is loaded in one go; further rows are revealed instantly.
  bool get isLoadingMore => false;

  bool get hasMore => _visibleCount < _allUsers.length;

  /// Number of ranked users in the connected user's category.
  int get totalUsersCount => _allUsers.length;

  int _currentUserRank = 0;
  int get currentUserRank => _currentUserRank;

  /// The connected user's row in the ranking, wherever it sits in the list.
  Map<String, dynamic>? get currentUserEntry =>
      _currentUserRank > 0 && _currentUserRank <= _allUsers.length
      ? _allUsers[_currentUserRank - 1]
      : null;

  int _requestId = 0;

  LeaderboardProvider();

  Future<void> fetchLeaderboard([String? currentUserId]) async {
    final requestId = ++_requestId;
    _isLoading = true;
    _allUsers = [];
    _visibleCount = 0;
    _leaderboardData = [];
    _currentUserRank = 0;
    notifyListeners();

    final result = await _leaderboardService.getLeaderboard(currentUserId);
    if (requestId != _requestId) return; // A newer fetch took over.

    _allUsers = result.users;
    _currentUserRank = result.currentUserRank;
    _visibleCount = math.min(_pageSize, _allUsers.length);
    _leaderboardData = _allUsers.sublist(0, _visibleCount);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMoreUsers([String? currentUserId]) async {
    if (_isLoading || !hasMore) return;

    _visibleCount = math.min(_visibleCount + _pageSize, _allUsers.length);
    _leaderboardData = _allUsers.sublist(0, _visibleCount);
    notifyListeners();
  }
}
