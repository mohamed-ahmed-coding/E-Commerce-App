import 'package:e_commerce_app/auth/cubit/auth_cubit.dart';
import 'package:e_commerce_app/core/api/dio_helper.dart';
import 'package:e_commerce_app/core/router/route_generation_cofig.dart';
import 'package:e_commerce_app/firebase_options.dart';
import 'package:e_commerce_app/home/cubit/product_cubit.dart';
import 'package:e_commerce_app/home/repo/product_repo.dart';
import 'package:e_commerce_app/home/repo/user_product_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants/app_colors.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dio = DioHelper();
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dio),
        RepositoryProvider<ProductRepo>(create: (_) => ProductRepo(dio)),
        RepositoryProvider<UserProductRepository>(
          create: (_) => UserProductRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit()),
          BlocProvider(
            create: (context) => ProductCubit(
              context.read<ProductRepo>(),
              context.read<UserProductRepository>(),
            ),
          ),
        ],
      child: ScreenUtilInit(
        designSize: const Size(360, 690),
        child: MaterialApp.router(
          title: 'E-Commerce App',
          theme: ThemeData(
            primaryColor: AppColors.primaryColor,
            scaffoldBackgroundColor: Colors.white,
            textTheme: GoogleFonts.poppinsTextTheme(
              Theme.of(context).textTheme,
            ),
          ),
          debugShowCheckedModeBanner: false,
          routerConfig: RouteGenerationConfig.goRouter,
        ),
      ),
      ),
    );
  }
}
