import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/purchase_product.dart';

class PurchaseService extends ChangeNotifier {
  static final PurchaseService _instance = PurchaseService._internal();
  factory PurchaseService() => _instance;
  PurchaseService._internal();

  final InAppPurchase _purchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  List<ProductDetails> _products = [];
  bool _isAvailable = false;
  bool _initialized = false;
  Set<String> _purchasedProducts = {};

  List<ProductDetails> get products => _products;
  bool get isAvailable => _isAvailable;
  Set<String> get purchasedProducts => _purchasedProducts;

  Future<void> initialize() async {
    if (_initialized) return;

    final available = await _purchase.isAvailable();
    _isAvailable = available;

    if (!available) {
      debugPrint('In-App Purchase is not available');
      _initialized = true;
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    _purchasedProducts =
        prefs.getStringList('purchased_products')?.toSet() ?? {};

    await _loadProducts();

    _subscription = _purchase.purchaseStream.listen(
      _handlePurchaseStream,
      onDone: () {
        _subscription?.cancel();
      },
      onError: (error) {
        debugPrint('Purchase stream error: $error');
      },
    );

    _initialized = true;
    notifyListeners();
  }

  Future<void> _loadProducts() async {
    final productIds = {PurchaseProduct.unlockAll.id};

    final response = await _purchase.queryProductDetails(productIds);

    _products = response.productDetails;
    notifyListeners();
  }

  void _handlePurchaseStream(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      _handlePurchase(purchase);
    }
  }

  Future<void> _handlePurchase(PurchaseDetails purchase) async {
    if (purchase.status == PurchaseStatus.pending) {
      debugPrint('Purchase pending');
      return;
    }

    if (purchase.status == PurchaseStatus.error) {
      debugPrint('Purchase error: ${purchase.error?.message}');
      return;
    }

    if (purchase.status == PurchaseStatus.purchased ||
        purchase.status == PurchaseStatus.restored) {
      await _deliverProduct(purchase);
      if (purchase.pendingCompletePurchase) {
        await _purchase.completePurchase(purchase);
      }
    }
  }

  Future<void> _deliverProduct(PurchaseDetails purchase) async {
    final prefs = await SharedPreferences.getInstance();
    final productId = purchase.productID;

    if (productId == PurchaseProduct.unlockAll.id) {
      _purchasedProducts.add(productId);
      await prefs.setStringList(
        'purchased_products',
        _purchasedProducts.toList(),
      );
      notifyListeners();
    }
  }

  Future<bool> purchase(PurchaseProduct product) async {
    if (!_isAvailable) {
      debugPrint('Store not available');
      return false;
    }

    final productDetail = _products.firstWhere(
      (p) => p.id == product.id,
      orElse: () => throw Exception('Product not found: ${product.id}'),
    );

    final purchaseParam = PurchaseParam(productDetails: productDetail);

    try {
      return await _purchase.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint('Purchase error: $e');
      return false;
    }
  }

  Future<void> restorePurchases() async {
    if (!_isAvailable) return;

    try {
      await _purchase.restorePurchases();
    } catch (e) {
      debugPrint('Restore purchases error: $e');
    }
  }

  bool hasPurchased(PurchaseProduct product) {
    return _purchasedProducts.contains(product.id);
  }

  ProductDetails? getProduct(PurchaseProduct product) {
    return _products.where((p) => p.id == product.id).firstOrNull;
  }

  String getProductPriceString(PurchaseProduct product) {
    final productDetail = getProduct(product);
    if (productDetail != null) {
      return productDetail.price;
    }
    return '¥${product.price}';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
