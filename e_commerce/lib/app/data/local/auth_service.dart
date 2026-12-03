import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends GetxService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _redirectRouteKey = 'redirect_route';

  late SharedPreferences _prefs;

  final RxBool isLoggedIn = false.obs;

  String? _redirectRoute;

  String? get redirectRoute =>
      _redirectRoute ?? _prefs.getString(_redirectRouteKey);

  Future<AuthService> init() async {
    _prefs = await SharedPreferences.getInstance();

    isLoggedIn.value = _prefs.getBool(_isLoggedInKey) ?? false;
    _redirectRoute = _prefs.getString(_redirectRouteKey);

    return this;
  }

  Future<void> login() async {
    await _prefs.setBool(_isLoggedInKey, true);
    isLoggedIn.value = true;
  }

  Future<void> logout() async {
    await _prefs.setBool(_isLoggedInKey, false);
    await clearRedirectRoute();

    isLoggedIn.value = false;
  }

  Future<void> saveRedirectRoute(String route) async {
    _redirectRoute = route;
    await _prefs.setString(_redirectRouteKey, route);
  }

  Future<void> clearRedirectRoute() async {
    _redirectRoute = null;
    await _prefs.remove(_redirectRouteKey);
  }
}
