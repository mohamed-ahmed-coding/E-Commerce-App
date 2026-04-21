import 'package:e_commerce_app/auth/screens/forgot_password_screen.dart';
import 'package:e_commerce_app/auth/screens/login_screen.dart';
import 'package:e_commerce_app/auth/screens/signup_screen.dart';
import 'package:e_commerce_app/cart/screen/cart_screen.dart';
import 'package:e_commerce_app/check/check_screen.dart';
import 'package:e_commerce_app/core/router/app_routes.dart';
import 'package:e_commerce_app/favorites/screen/favorites_screen.dart';
import 'package:e_commerce_app/home/models/product_model.dart';
import 'package:e_commerce_app/home/screens/product_details_screen.dart';
import 'package:e_commerce_app/home/screens/home_screen.dart';
import 'package:e_commerce_app/profile/profile_screen.dart';
import 'package:e_commerce_app/search/screen/search_screen.dart';
import 'package:e_commerce_app/splash/splash_screen.dart';
import 'package:go_router/go_router.dart';

class RouteGenerationConfig {
  static GoRouter goRouter = GoRouter(
    initialLocation: AppRoutes.checkScreen,
    routes: [
      GoRoute(
        path: AppRoutes.checkScreen,
        name: AppRoutes.checkScreen,
        builder: (context, state) {
          return const CheckScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.splashScreen,
        name: AppRoutes.splashScreen,
        builder: (context, state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.homeScreen,
        name: AppRoutes.homeScreen,
        builder: (context, state) {
          return const HomeScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.loginScreen,
        name: AppRoutes.loginScreen,
        builder: (context, state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.signupScreen,
        name: AppRoutes.signupScreen,
        builder: (context, state) {
          return const SignupScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPasswordScreen,
        name: AppRoutes.forgotPasswordScreen,
        builder: (context, state) {
          return const ForgotPasswordScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.searchScreen,
        name: AppRoutes.searchScreen,
        builder: (context, state) {
          return const SearchScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.productDetailsScreen,
        name: AppRoutes.productDetailsScreen,
        builder: (context, state) {
          final product = state.extra as Product;
          return ProductDetailsScreen(product: product);
        },
      ),
      GoRoute(
        path: AppRoutes.cartScreen,
        name: AppRoutes.cartScreen,
        builder: (context, state) {
          return const CartScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.favoritesScreen,
        name: AppRoutes.favoritesScreen,
        builder: (context, state) {
          return const FavoritesScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.profileScreen,
        name: AppRoutes.profileScreen,
        builder: (context, state) {
          return const ProfileScreen();
        },
      ),
    ],
  );
}
