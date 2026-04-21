import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';
import '../repo/product_repo.dart';
import '../repo/user_product_repository.dart';

part 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepo _productRepository;
  final UserProductRepository _userProductRepository;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Product> _allProducts = [];
  Set<int> _favoriteIds = {};
  Set<int> _cartIds = {};

  ProductCubit(this._productRepository, this._userProductRepository)
      : super(const ProductInitial());

  Future<void> initializeUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      _favoriteIds = await _userProductRepository.getFavoriteIds(uid);
      _cartIds = await _userProductRepository.getCartIds(uid);
      _allProducts = _applyUserState(_allProducts);
      if (_allProducts.isNotEmpty) {
        emit(ProductFavoritesUpdated(List.from(_allProducts)));
      }
    } catch (e) {
      debugPrint('ProductCubit: failed to load user data: $e');
    }
  }

  Future<void> getProducts() async {
    debugPrint('ProductCubit: getProducts() called');
    emit(const ProductLoading());
    try {
      debugPrint('ProductCubit: Fetching products...');
      final products = await _productRepository.getProducts();
      _allProducts = _applyUserState(products);
      debugPrint('ProductCubit: Successfully loaded ${products.length} products');
      emit(ProductsLoaded(_allProducts));
    } catch (e) {
      debugPrint('ProductCubit: Error loading products: $e');
      emit(ProductError(e.toString()));
    }
  }

  Future<void> getProductsByCategory(String category) async {
    emit(const ProductLoading());
    try {
      final products = await _productRepository.getProductsByCategory(category);
      _allProducts = _applyUserState(products);
      emit(ProductsLoaded(_allProducts));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> searchProducts(String query) async {
    emit(const ProductLoading());
    try {
      final products = await _productRepository.searchProducts(query);
      _allProducts = _applyUserState(products);
      emit(ProductsLoaded(_allProducts));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> toggleFavorite(Product product) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      emit(const ProductError('Please login to manage favorites.'));
      return;
    }

    try {
      final isFavorite = _favoriteIds.contains(product.id);
      if (isFavorite) {
        await _userProductRepository.removeFavorite(uid, product.id);
        _favoriteIds.remove(product.id);
      } else {
        await _userProductRepository.addFavorite(uid, product);
        _favoriteIds.add(product.id);
      }

      final updatedProduct = product.copyWith(isFavorite: !product.isFavorite);
      final index = _allProducts.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _allProducts[index] = updatedProduct;
      }

      emit(ProductFavoritesUpdated(List.from(_allProducts)));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Stream<List<Product>> watchFavorites() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream<List<Product>>.empty();
    return _userProductRepository.watchFavorites(uid);
  }

  Future<void> addToCart(Product product) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      emit(const ProductError('Please login to add items to cart.'));
      return;
    }
    try {
      await _userProductRepository.addToCart(uid, product);
      _cartIds.add(product.id);
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Stream<List<CartItem>> watchCartItems() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream<List<CartItem>>.empty();
    return _userProductRepository.watchCartItems(uid);
  }

  Future<void> removeFromCart(int productId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _userProductRepository.removeFromCart(uid, productId);
      _cartIds.remove(productId);
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> decrementCartItem(int productId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _userProductRepository.decrementCartItem(uid, productId);
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  List<Product> _applyUserState(List<Product> products) {
    return products
        .map((product) => product.copyWith(
              isFavorite: _favoriteIds.contains(product.id),
            ))
        .toList();
  }
}
