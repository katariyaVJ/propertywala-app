import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/app_image_cache_manager.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize memory cache limits & image decode optimizations
  AppImageCacheManager.initializeCache(maxMegabytes: 120);
  await SessionService.init();
  runApp(const PropertywalaApp());
}

class PropertywalaApp extends StatelessWidget {
  const PropertywalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Propertywala',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: ToastService.messengerKey,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.background,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.primary),
          titleTextStyle: TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        // Smooth physics across iOS & Android devices
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        useMaterial3: true,
      ),
      home: SessionService.getInitialScreen(),
    );
  }
}

