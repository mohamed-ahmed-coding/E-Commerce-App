import 'package:e_commerce_app/auth/cubit/auth_cubit.dart';
import 'package:e_commerce_app/auth/cubit/auth_state.dart';
import 'package:e_commerce_app/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().checkAuthStatus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated || state is AuthSuccess) {
          GoRouter.of(context).go('/homeScreen');
        } else if (state is AuthUnauthenticated || state is AuthError) {
          GoRouter.of(context).go('/splashScreen');
        }
      },
      child: const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor), // Shows briefly while checking
        ),
      ),
    );
  }
}
