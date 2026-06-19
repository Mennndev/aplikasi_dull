import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  String? role;

  Future<bool> login(
      String username,
      String password) async {
    final user =
        await DatabaseHelper.instance.login(
      username,
      password,
    );

    if (user != null) {
      role = user['role'];
      notifyListeners();
      return true;
    }

    return false;
  }
}