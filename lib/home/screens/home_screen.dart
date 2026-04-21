import 'package:e_commerce_app/auth/repo/user_repository.dart';
import 'package:e_commerce_app/constants/app_colors.dart';
import 'package:e_commerce_app/core/router/app_routes.dart';
import 'package:e_commerce_app/home/cubit/product_cubit.dart';
import 'package:e_commerce_app/home/widgets/custom_category_item.dart';
import 'package:e_commerce_app/home/widgets/nav_bar.dart';
import 'package:e_commerce_app/home/widgets/product_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController searchController = TextEditingController();
  final UserRepository _userRepository = UserRepository();
  String? _firestoreName;
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProductCubit>().initializeUserData();
        context.read<ProductCubit>().getProducts();
      }
    });
  _loadUserName();
}

  void _loadProducts() {
    debugPrint('HomeScreen: _loadProducts() called');
    context.read<ProductCubit>().getProducts();
  }

  Future<void> _loadUserName() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final user = await _userRepository.getUser(uid);
    if (!mounted) return;
    setState(() {
      _firestoreName = (user?.name != null && user!.name!.isNotEmpty) ? user.name : null;
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      selectedCategory = category;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String greeting() {
      var hour = DateTime.now().hour;
      if (hour < 5) {
        return "Good Night";
      } else if (hour < 12) {
        return "Good Morning";
      } else if (hour < 18) {
        return "Good Afternoon";
      } else {
        return "Good Evening";
      }
    }

    final User? currentUser = FirebaseAuth.instance.currentUser;
    final String welcomeName = _firestoreName ?? currentUser?.displayName ?? 'Friend';
    final String avatarUrl = currentUser?.photoURL ?? '';
    final String welcome = greeting();

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 25.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "$welcome : \n$welcomeName",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.blackColor),
                  ),
                  InkWell(
                    onTap: () {
                      GoRouter.of(context).push("/profileScreen");
                    },
                    child: CircleAvatar(
                      radius: 20.r,
                      backgroundImage: avatarUrl.isNotEmpty
                          ? NetworkImage(avatarUrl)
                          : null,
                      backgroundColor: AppColors.whiteColor,
                      child: avatarUrl.isEmpty
                          ? Container(
                            width: 60.w,
                            height: 60.h,
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                                Icons.person,
                                color: AppColors.greyColor,
                                size: 35.r,
                              ),
                          )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: searchController,
                readOnly: true,
                onTap: () {
                  GoRouter.of(context).push(AppRoutes.searchScreen);
                },
                cursorColor: AppColors.primaryColor,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.whiteColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide(
                      color: AppColors.secondaryTextColor
                    )
                  ),
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search),
                  ),
                ),
            ),
            SizedBox(height: 15.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Categories :',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.blackColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              height: 44.h,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                children: [
                  CustomCategoryItem(
                    title: 'All',
                    isSelected: selectedCategory == 'All',
                    onTap: () {
                      _onCategorySelected('All');
                      context.read<ProductCubit>().getProducts();
                    },
                  ),
                  CustomCategoryItem(
                    title: 'Furniture',
                    isSelected: selectedCategory == 'Furniture',
                    onTap: () {
                      _onCategorySelected('Furniture');
                      context.read<ProductCubit>().getProductsByCategory('furniture');
                    },
                  ),
                  CustomCategoryItem(
                    title: 'Electronics',
                    isSelected: selectedCategory == 'Electronics',
                    onTap: () {
                      _onCategorySelected('Electronics');
                      context.read<ProductCubit>().getProductsByCategory('laptops');
                    },
                  ),
                  CustomCategoryItem(
                    title: 'Clothing',
                    isSelected: selectedCategory == 'Clothing',
                    onTap: () {
                      _onCategorySelected('Clothing');
                      context.read<ProductCubit>().getProductsByCategory('mens-shirts');
                    },
                  ),
                  CustomCategoryItem(
                    title: 'Shoes',
                    isSelected: selectedCategory == 'Shoes',
                    onTap: () {
                      _onCategorySelected('Shoes');
                      context.read<ProductCubit>().getProductsByCategory('mens-shirts');
                    },
                  ),
                  CustomCategoryItem(
                    title: 'Accessories',
                    isSelected: selectedCategory == 'Accessories',
                    onTap: () {
                      _onCategorySelected('Accessories');
                      context.read<ProductCubit>().getProductsByCategory('sunglasses');
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 25.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22.r),
                child: Stack(
                  children: [
                    Image.asset(
                      'assets/images/home.jpg',
                      width: double.infinity,
                      height: 200.h,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      width: double.infinity,
                      height: 200.h,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.6)
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Summer Reveal',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: AppColors.whiteColor,
                            ),
                          ),
                          Text(
                            '50% off\nEverything',
                            style: TextStyle(
                              fontSize: 36.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.whiteColor,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          InkWell(
                            onTap: () {},
                            child: Container(
                              width: 135,
                              height: 40.h,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(22.r),
                              ),
                              child: Text(
                                'Shop Now',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                  ],
                )
              )
            ),
            SizedBox(height: 20.h),
            // Products GridView
            BlocBuilder<ProductCubit, ProductState>(
              builder: (context, state) {
                if (state is ProductInitial || state is ProductLoading) {
                  return SizedBox(
                    height: 400.h,
                    child: const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryColor),
                    ),
                  );
                } else if (state is ProductsLoaded) {
                    if (state.products.isEmpty) {
                      return SizedBox(
                        height: 300.h,
                        child: Center(
                          child: Text(
                            'No products available',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }
                    return GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 16.h,
                        childAspectRatio: 0.65,
                      ),
                      itemCount: state.products.length,
                      itemBuilder: (context, index) {
                        return ProductCard(
                          product: state.products[index],
                        );
                      },
                    );
                  } else if (state is ProductFavoritesUpdated) {
                    if (state.products.isEmpty) {
                      return SizedBox(
                        height: 300.h,
                        child: Center(
                          child: Text(
                            'No products available',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }
                    return GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 16.h,
                        childAspectRatio: 0.65,
                      ),
                      itemCount: state.products.length,
                      itemBuilder: (context, index) {
                        return ProductCard(
                          product: state.products[index],
                        );
                      },
                    );
                  } else if (state is ProductError) {
                    return SizedBox(
                      height: 300.h,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48.r,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: _loadProducts,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return SizedBox(height: 400.h);
                },
            ),
            SizedBox(height: 30.h),
          ],
        ),
      ),
      bottomNavigationBar: const NavBar(),
    );
  }
}
