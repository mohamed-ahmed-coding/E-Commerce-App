import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commerce_app/home/models/product_model.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({
    required this.product,
    required this.quantity,
  });

  double get totalPrice => product.price * quantity;
}

class UserProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic> _toStringDynamicMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map(
        (key, val) => MapEntry(key.toString(), val),
      );
    }
    return <String, dynamic>{};
  }

  CollectionReference<Map<String, dynamic>> _favoritesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  CollectionReference<Map<String, dynamic>> _cartRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('cart');
  }

  Future<Set<int>> getFavoriteIds(String uid) async {
    final snapshot = await _favoritesRef(uid).get();
    return snapshot.docs
        .map((doc) => int.tryParse(doc.id))
        .whereType<int>()
        .toSet();
  }

  Future<Set<int>> getCartIds(String uid) async {
    final snapshot = await _cartRef(uid).get();
    return snapshot.docs
        .map((doc) => int.tryParse(doc.id))
        .whereType<int>()
        .toSet();
  }

  Future<void> addFavorite(String uid, Product product) async {
    await _favoritesRef(uid).doc(product.id.toString()).set({
      ...product.toJson(),
      'isFavorite': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(String uid, int productId) async {
    await _favoritesRef(uid).doc(productId.toString()).delete();
  }

  Stream<List<Product>> watchFavorites(String uid) {
    return _favoritesRef(uid).snapshots().map((snapshot) {
      final products = snapshot.docs
          .map(
            (doc) => Product.fromJson(_toStringDynamicMap(doc.data()))
                .copyWith(isFavorite: true),
          )
          .toList();
      products.sort((a, b) => a.title.compareTo(b.title));
      return products;
    });
  }

  Future<void> addToCart(String uid, Product product) async {
    final docRef = _cartRef(uid).doc(product.id.toString());
    final doc = await docRef.get();
    final currentQty = (doc.data()?['quantity'] as num?)?.toInt() ?? 0;
    await docRef.set({
      'product': product.toJson(),
      'quantity': currentQty + 1,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromCart(String uid, int productId) async {
    await _cartRef(uid).doc(productId.toString()).delete();
  }

  Future<void> decrementCartItem(String uid, int productId) async {
    final docRef = _cartRef(uid).doc(productId.toString());
    final doc = await docRef.get();
    if (!doc.exists) return;
    final currentQty = (doc.data()?['quantity'] as num?)?.toInt() ?? 1;
    if (currentQty <= 1) {
      await docRef.delete();
      return;
    }
    await docRef.set({
      'quantity': currentQty - 1,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<CartItem>> watchCartItems(String uid) {
    return _cartRef(uid).snapshots().map((snapshot) {
      final items = snapshot.docs.map((doc) {
        final data = _toStringDynamicMap(doc.data());
        final productMap = _toStringDynamicMap(data['product']);
        final sourceMap = productMap.isNotEmpty ? productMap : data;
        final quantity = (data['quantity'] as num?)?.toInt() ?? 1;
        return CartItem(
          product: Product.fromJson(sourceMap),
          quantity: quantity,
        );
      }).toList();
      items.sort((a, b) => a.product.title.compareTo(b.product.title));
      return items;
    });
  }
}
