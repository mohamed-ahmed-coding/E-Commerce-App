import 'package:dio/dio.dart';
import 'package:e_commerce_app/core/api/api_constants.dart';
import 'package:e_commerce_app/core/api/dio_helper.dart';
import 'package:e_commerce_app/home/models/product_model.dart';

class ProductRepo {
  final DioHelper? dio;

  ProductRepo(this.dio);

  Future<List<Product>> getProducts() async {
    try {
      final response = await dio!.getData(
        ApiConstants.products,
        {
          "limit": 12,
        },
      );

      final data = response.data['products'] as List?;
      if (data == null) return [];
      return data.map((e) => Product.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(_humanizeError(e));
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final response = await dio!.getData(
        '${ApiConstants.productsByCategory}/$category',
        {},
      );

      final data = response.data['products'] as List?;
      if (data == null) return [];
      return data.map((e) => Product.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(_humanizeError(e));
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await dio!.getData(
        ApiConstants.search,
        {
          "q": query,
          "limit": 20,
        },
      );

      final data = response.data['products'] as List?;
      if (data == null) return [];
      return data.map((e) => Product.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(_humanizeError(e));
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<Product> getProductDetails(int id) async {
    try {
      final response = await dio!.getData(
        '/products/$id',
        {},
      );

      return Product.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_humanizeError(e));
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  String _humanizeError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 404) return 'Product not found. Please try again.';
    if (status == 500) return 'Server error. Please try again later.';
    if (status == null) return 'Network error. Check your internet connection.';
    return e.message ?? 'An error occurred while fetching data.';
  }
}
