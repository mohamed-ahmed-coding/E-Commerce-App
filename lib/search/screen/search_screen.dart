import 'package:e_commerce_app/constants/app_colors.dart';
import 'package:e_commerce_app/core/router/app_routes.dart';
import 'package:e_commerce_app/home/cubit/product_cubit.dart';
import 'package:e_commerce_app/home/models/product_model.dart';
import 'package:e_commerce_app/home/widgets/custom_category_item.dart';
import 'package:e_commerce_app/home/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductCubit>().initializeUserData();
      context.read<ProductCubit>().getProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadCurrentSelection() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      context.read<ProductCubit>().searchProducts(query);
      return;
    }
    if (selectedCategory == 'All') {
      context.read<ProductCubit>().getProducts();
    } else {
      final categoryApiValue = _categoryApiValue(selectedCategory);
      context.read<ProductCubit>().getProductsByCategory(categoryApiValue);
    }
  }

  String _categoryApiValue(String category) {
    switch (category) {
      case 'Furniture':
        return 'furniture';
      case 'Electronics':
        return 'laptops';
      case 'Clothing':
        return 'mens-shirts';
      case 'Shoes':
        return 'mens-shoes';
      case 'Accessories':
        return 'sunglasses';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.homeScreen);
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text('Search'),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            SizedBox(height: 10.h),
            TextField(
              controller: _searchController,
              cursorColor: AppColors.primaryColor,
              onChanged: (_) => _loadCurrentSelection(),
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.whiteColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                  borderSide: BorderSide(
                    color: AppColors.secondaryTextColor,
                  ),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            SizedBox(
              height: 44.h,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _categoryItem('All'),
                  _categoryItem('Furniture'),
                  _categoryItem('Electronics'),
                  _categoryItem('Clothing'),
                  _categoryItem('Shoes'),
                  _categoryItem('Accessories'),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            Expanded(
              child: BlocBuilder<ProductCubit, ProductState>(
                builder: (context, state) {
                  if (state is ProductInitial || state is ProductLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      ),
                    );
                  }

                  if (state is ProductError) {
                    return Center(
                      child: Text(
                        state.message,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final List<Product> products = state is ProductsLoaded
                      ? state.products
                      : state is ProductFavoritesUpdated
                          ? state.products
                          : <Product>[];

                  if (products.isEmpty) {
                    return const Center(
                      child: Text('No products found'),
                    );
                  }

                  return GridView.builder(
                    itemCount: products.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 16.h,
                      childAspectRatio: 0.65,
                    ),
                    itemBuilder: (context, index) {
                      return ProductCard(product: products[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryItem(String title) {
    return CustomCategoryItem(
      title: title,
      isSelected: selectedCategory == title,
      onTap: () {
        setState(() {
          selectedCategory = title;
        });
        _loadCurrentSelection();
      },
    );
  }
}
