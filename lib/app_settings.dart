import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  bool darkMode;
  bool loggedIn;
  String studentName;

  AppSettings({
    this.darkMode = false,
    this.loggedIn = false,
    this.studentName = 'Student',
  });

  Future<void> toggleDarkMode(bool value) async {
    darkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }

  Future<void> toggleLoggedIn() async {
    loggedIn = !loggedIn;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logged_in', loggedIn);
  }

  Future<void> setStudentName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      studentName = trimmed;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('student_name', trimmed);
    }
  }

  Future<void> resetPreferences() async {
    darkMode = false;
    loggedIn = false;
    studentName = 'Student';
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('dark_mode');
    await prefs.remove('logged_in');
    await prefs.remove('student_name');
  }
}
