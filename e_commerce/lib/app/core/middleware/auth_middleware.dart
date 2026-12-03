import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/local/auth_service.dart';
import '../../routes/app_pages.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<AuthService>();

    if (!authService.isLoggedIn.value) {
      unawaited(authService.saveRedirectRoute(route ?? Routes.CHECKOUT));

      return const RouteSettings(name: Routes.LOGIN);
    }

    return null;
  }
}
