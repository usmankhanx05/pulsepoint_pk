import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class AdminProvider extends ChangeNotifier {
  int totalUsers = 0;
  bool _loading = false;
  bool get isLoading => _loading;

  Future<void> loadStats() async {
    _loading = true;
    notifyListeners();
    totalUsers = await DB.getTotalUsers();
    _loading = false;
    notifyListeners();
  }
}