import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// The full ranking of the connected user's category, best first.
class LeaderboardResult {
  final List<Map<String, dynamic>> users;

  /// 1-based rank of the connected user in [users], 0 when they are not ranked.
  final int currentUserRank;

  const LeaderboardResult({required this.users, required this.currentUserRank});

  static const empty = LeaderboardResult(users: [], currentUserRank: 0);
}

class LeaderboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final Map<String, String> _pharmacyCategoryCache = {};

  static const String _defaultCategory = 'Pharmacie';
  static const String _dermoRole = 'Dermo-conseiller';

  /// Roles that never appear in the préparateurs' ranking.
  static const Set<String> _excludedRoles = {
    _dermoRole,
    'preparateur_manager',
    'mystery',
    'admin',
  };

  static double _toDouble(dynamic value) =>
      value is num ? value.toDouble() : 0.0;

  /// Validated points: `totalPointsValidated`, or `points` on older documents.
  static double validatedPoints(Map<String, dynamic> data) =>
      data['totalPointsValidated'] is num
      ? _toDouble(data['totalPointsValidated'])
      : _toDouble(data['points']);

  /// Points the ranking is based on: validated + not yet validated.
  static double cumulativePoints(Map<String, dynamic> data) =>
      validatedPoints(data) + _toDouble(data['pointsInvalid']);

  /// Orders [users] by cumulative points and numbers them from 1.
  ///
  /// Ties are broken by validated points, then by name, so the order is the
  /// same on every device.
  @visibleForTesting
  static List<Map<String, dynamic>> rank(List<Map<String, dynamic>> users) {
    final sorted = [...users]
      ..sort((a, b) {
        final byCumulative = (b['pointsCumules'] as num).compareTo(
          a['pointsCumules'] as num,
        );
        if (byCumulative != 0) return byCumulative;
        final byValidated = (b['totalPointsValidated'] as num).compareTo(
          a['totalPointsValidated'] as num,
        );
        if (byValidated != 0) return byValidated;
        final byName = '${a['name']}'.toLowerCase().compareTo(
          '${b['name']}'.toLowerCase(),
        );
        if (byName != 0) return byName;
        return '${a['userId']}'.compareTo('${b['userId']}');
      });
    for (var i = 0; i < sorted.length; i++) {
      sorted[i]['rank'] = i + 1;
    }
    return sorted;
  }

  Future<void> _loadPharmacyCategories(Set<String> pharmacyIds) async {
    final missing = pharmacyIds
        .where((id) => !_pharmacyCategoryCache.containsKey(id))
        .toList();
    if (missing.isEmpty) return;

    final futures = <Future<QuerySnapshot<Map<String, dynamic>>>>[];
    for (var i = 0; i < missing.length; i += 10) {
      futures.add(
        _firestore
            .collection('pharmacies')
            .where(
              FieldPath.documentId,
              whereIn: missing.skip(i).take(10).toList(),
            )
            .get(),
      );
    }
    for (final snapshot in await Future.wait(futures)) {
      for (final doc in snapshot.docs) {
        final cat = (doc.data()['clientCategory'] as String? ?? '').trim();
        _pharmacyCategoryCache[doc.id] = cat.isEmpty ? _defaultCategory : cat;
      }
    }
    // Pharmacies that no longer exist fall back to the default category.
    for (final id in missing) {
      _pharmacyCategoryCache.putIfAbsent(id, () => _defaultCategory);
    }
  }

  String _categoryOf(Map<String, dynamic> data) {
    final own = (data['pharmacyCategory'] as String? ?? '').trim();
    if (own.isNotEmpty) return own;
    final pharmacyId = data['pharmacyId'] as String? ?? '';
    return _pharmacyCategoryCache[pharmacyId] ?? _defaultCategory;
  }

  /// Ranking of every active user in the connected user's category, ordered
  /// by cumulative points (validated + not yet validated).
  ///
  /// Dermo-conseillers are ranked among themselves, all categories together.
  ///
  /// The cumulative total is not stored on the user document, so Firestore
  /// cannot order by it: the active users are read once and ranked here, which
  /// also gives an exact rank and an exact count for the category.
  Future<LeaderboardResult> getLeaderboard([String? currentUserId]) async {
    final hasUser = currentUserId != null && currentUserId.isNotEmpty;

    try {
      Map<String, dynamic>? me;
      if (hasUser) {
        final myDoc = await _firestore
            .collection('users')
            .doc(currentUserId)
            .get();
        me = myDoc.data();
      }
      final isDermo = me?['role'] == _dermoRole;

      Query<Map<String, dynamic>> query = _firestore
          .collection('users')
          .where('status', isEqualTo: 'active');
      if (isDermo) {
        query = query.where('role', isEqualTo: _dermoRole);
      }
      final snapshot = await query.get();

      // Users (and the connected user) without a stored category take their
      // pharmacy's one.
      final pharmacyIds = <String>{};
      void collect(Map<String, dynamic> data) {
        final cat = (data['pharmacyCategory'] as String? ?? '').trim();
        final pharmacyId = data['pharmacyId'] as String? ?? '';
        if (cat.isEmpty && pharmacyId.isNotEmpty) pharmacyIds.add(pharmacyId);
      }

      if (me != null) collect(me);
      for (final doc in snapshot.docs) {
        collect(doc.data());
      }
      await _loadPharmacyCategories(pharmacyIds);

      final myCategory = me != null ? _categoryOf(me) : _defaultCategory;

      final users = <Map<String, dynamic>>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (!isDermo) {
          if (_excludedRoles.contains(data['role'] as String? ?? '')) continue;
          if (_categoryOf(data) != myCategory) continue;
        }
        final validated = validatedPoints(data);
        final cumulative = cumulativePoints(data);
        users.add({
          'userId': doc.id,
          'name': data['name'] ?? 'Unknown',
          'avatarUrl': data['avatarUrl'] ?? '',
          'points': cumulative,
          'pointsCumules': cumulative,
          'totalPointsValidated': validated,
        });
      }

      final ranked = rank(users);
      final myIndex = hasUser
          ? ranked.indexWhere((u) => u['userId'] == currentUserId)
          : -1;

      return LeaderboardResult(users: ranked, currentUserRank: myIndex + 1);
    } catch (e) {
      debugPrint('[LEADERBOARD] Error: $e');
      return LeaderboardResult.empty;
    }
  }

  static void clearCache([String? period]) {
    _pharmacyCategoryCache.clear();
  }
}
