enum PurchaseProduct {
  unlockAll('unlock_all_categorie', '解锁全部领域', '解锁所有8个知识领域，无需逐个闯关', 18.0);

  const PurchaseProduct(this.id, this.title, this.description, this.price);

  final String id;
  final String title;
  final String description;
  final double price;
}

class PurchaseResult {
  final bool success;
  final PurchaseProduct? product;
  final String? error;

  PurchaseResult({required this.success, this.product, this.error});
}
