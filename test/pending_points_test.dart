import 'package:flutter_test/flutter_test.dart';
import 'package:novopharma/models/sale.dart';

Sale _sale(String status, double points) => Sale(
  id: status,
  userId: 'u',
  pharmacyId: 'p',
  productId: 'x',
  productNameSnapshot: 'x',
  quantity: 1,
  pointsEarned: points,
  saleDate: DateTime(2026, 12, 2),
  totalPrice: 0,
  status: status,
);

void main() {
  group('Sale.sumPendingPoints', () {
    test('counts only sales waiting for validation', () {
      final sales = [
        _sale('pending', 10),
        _sale('pending', 2.5),
        _sale('approved', 100),
        _sale('rejected', 50),
        _sale('cancelled', 30),
      ];
      expect(Sale.sumPendingPoints(sales), 12.5);
    });

    test('is zero without sales', () {
      expect(Sale.sumPendingPoints([]), 0);
    });
  });
}
