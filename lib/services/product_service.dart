import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:novopharma/models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  Future<List<Product>> getProducts() async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();
      final List<Product> products = querySnapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
      return products;
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }

  /// Looks a product up by its scanned barcode.
  ///
  /// The scanned value often isn't byte-identical to the stored SKU:
  /// - SKUs imported from Excel lose their leading zeros (numeric cells).
  /// - iOS reports UPC-A (12 digits) as EAN-13 with a leading '0', Android
  ///   reports it as 12 digits.
  /// - Some older products may have the SKU stored as a number.
  /// So we query every equivalent spelling of the barcode at once.
  Future<Product?> getProductBySku(String sku) async {
    final candidates = Product.skuLookupCandidates(sku);
    if (candidates.isEmpty) return null;
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('sku', whereIn: candidates)
          .limit(10)
          .get();
      var docs = querySnapshot.docs;

      // Fallback: stored SKU has stray spaces / invisible characters (saved
      // untrimmed from the back-office form), so no exact query can hit it.
      // Compare normalized SKUs client-side. Only runs on a miss.
      if (docs.isEmpty) {
        final target = Product.normalizeSku(sku);
        final all = await _firestore.collection(_collection).get();
        docs = all.docs.where((d) {
          final stored = (d.data())['sku'];
          return stored != null &&
              stored.toString().trim().isNotEmpty &&
              Product.normalizeSku(stored.toString()) == target;
        }).toList();
        if (docs.isEmpty) return null;
      }

      // Prefer an exact match, then an enabled product, then anything.
      final trimmed = sku.trim();
      final products = docs.map((doc) => Product.fromFirestore(doc)).toList();
      return products.firstWhere(
        (p) => p.sku == trimmed,
        orElse: () => products.firstWhere(
          (p) => p.isEnabled,
          orElse: () => products.first,
        ),
      );
    } catch (e) {
      print('Error fetching product by sku: $e');
      return null;
    }
  }

  Future<Product?> getProductById(String id) async {
    try {
      final docSnapshot = await _firestore
          .collection(_collection)
          .doc(id)
          .get();
      if (docSnapshot.exists) {
        return Product.fromFirestore(docSnapshot);
      }
      return null;
    } catch (e) {
      print('Error fetching product by id: $e');
      return null;
    }
  }

  /// Firestore rejects a `whereIn` filter with more than 30 values.
  static const int _whereInLimit = 30;

  /// Loads products by document id, keeping the order of [ids].
  ///
  /// Queries in batches of [_whereInLimit]: challenges and goals can list more
  /// products than a single `whereIn` accepts. A failing batch is logged and
  /// skipped so it doesn't hide the products of the others.
  Future<List<Product>> getProductsByIds(List<String> ids) async {
    // An empty id or one containing '/' makes the whole query throw.
    final validIds = ids
        .where((id) => id.isNotEmpty && !id.contains('/'))
        .toSet()
        .toList();

    final batches = await Future.wait([
      for (var i = 0; i < validIds.length; i += _whereInLimit)
        _getProductBatch(validIds.skip(i).take(_whereInLimit).toList()),
    ]);

    final byId = {
      for (final product in batches.expand((batch) => batch))
        product.id: product,
    };
    return [
      for (final id in validIds)
        if (byId[id] case final product?) product,
    ];
  }

  Future<List<Product>> _getProductBatch(List<String> ids) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where(FieldPath.documentId, whereIn: ids)
          .get();
      return querySnapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error fetching products by ids: $e');
      return [];
    }
  }
}
