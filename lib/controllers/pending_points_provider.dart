import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:novopharma/controllers/auth_provider.dart';
import 'package:novopharma/models/sale.dart';
import 'package:novopharma/services/sale_service.dart';

/// Points of the scans the user submitted that are not validated yet, kept up
/// to date as sales are added, validated or rejected.
class PendingPointsProvider with ChangeNotifier {
  final SaleService _saleService = SaleService();

  String? _userId;
  double? _pendingPoints;
  StreamSubscription<List<Sale>>? _salesSubscription;

  /// Null until the sales have loaded.
  double? get pendingPoints => _pendingPoints;

  void update(AuthProvider authProvider) {
    final userId = authProvider.userProfile?.uid;
    if (userId == _userId) return;

    _userId = userId;
    _pendingPoints = null;
    _salesSubscription?.cancel();
    _salesSubscription = null;

    if (userId != null) {
      _salesSubscription = _saleService.streamSales(userId).listen(
        (sales) {
          _pendingPoints = Sale.sumPendingPoints(sales);
          notifyListeners();
        },
        onError: (error) {
          debugPrint('[PendingPointsProvider] Sales stream error: $error');
          _pendingPoints = null;
          notifyListeners();
        },
      );
    }
  }

  @override
  void dispose() {
    _salesSubscription?.cancel();
    super.dispose();
  }
}
