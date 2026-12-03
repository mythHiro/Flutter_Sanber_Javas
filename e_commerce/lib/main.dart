import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings/app_bindings.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/auth_service.dart';
import 'app/data/local/storage_service.dart';
import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = await Get.putAsync(() => StorageService().init());

  final authService = await Get.putAsync(() => AuthService().init());

  final initialRoute = authService.isLoggedIn.value
      ? Routes.HOME
      : Routes.LOGIN;

  runApp(
    GetMaterialApp(
      title: 'KicksStore',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: storageService.themeMode,
      initialBinding: AppBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.routes,
    ),
  );
}
