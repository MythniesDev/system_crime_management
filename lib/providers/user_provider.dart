import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_helper.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final user = await DatabaseHelper.instance.getUser(email, password);
    _user = user;
    
    _isLoading = false;
    notifyListeners();
    return user != null;
  }

  Future<bool> register(UserModel user) async {
    _isLoading = true;
    notifyListeners();

    try {
      final id = await DatabaseHelper.instance.createUser(user);
      _isLoading = false;
      notifyListeners();
      return id > 0;
    } catch (e) {
      debugPrint("Registration Error: $e");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    await DatabaseHelper.instance.updateUser(updatedUser);
    _user = updatedUser;
    notifyListeners();
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
