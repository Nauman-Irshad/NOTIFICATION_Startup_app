import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/platform_utils.dart';

class TaskProvider with ChangeNotifier {
  List<String> _todayTasks = [];
  Map<String, List<String>> _history = {};
  bool _isSubmitted = false;

  List<String> get todayTasks => _todayTasks;
  Map<String, List<String>> get history => _history;
  bool get isSubmitted => _isSubmitted;

  TaskProvider() {
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    _isSubmitted = prefs.getBool('isSubmitted') ?? false;
    _todayTasks = prefs.getStringList('todayTasks') ?? List.filled(6, "");
    
    // Load history from SharedPreferences
    final historyData = prefs.getString('history') ?? '{}';
    final Map<String, dynamic> decoded = json.decode(historyData);
    _history = decoded.map((key, value) => MapEntry(key, List<String>.from(value)));
    
    notifyListeners();
  }

  void updateTask(int index, String value) {
    if (index >= 0 && index < _todayTasks.length) {
      _todayTasks[index] = value;
      _saveToPrefs();
      notifyListeners();
    }
  }

  bool get canSubmit => _todayTasks.where((t) => t.trim().isNotEmpty).length >= 6;

  Future<void> submitTasks() async {
    if (!canSubmit) return;

    _isSubmitted = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSubmitted', true);
    
    // Save to History in SharedPreferences
    final today = DateTime.now().toIso8601String().split('T')[0];
    _history[today] = List.from(_todayTasks);
    await prefs.setString('history', json.encode(_history));

    // Call Python storage manager only on compatible desktop platforms
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      await _invokePythonStorage();
    }
    
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('todayTasks', _todayTasks);
  }

  Future<void> _invokePythonStorage() async {
    try {
      await PlatformProcess.run('python', [
        'backend/storage_manager.py',
        'save_today',
        ..._todayTasks
      ]);
    } catch (e) {
      print("Python storage bridge skipped: $e");
    }
  }

  Future<String?> generateWallpaper() async {
    if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
      print("Wallpaper generation via Python is only supported on Desktop.");
      return null;
    }
    try {
      final result = await PlatformProcess.run('python', [
        'backend/wallpaper_gen.py',
        ..._todayTasks
      ]);
      final output = result.stdout.toString();
      if (output.contains("WALLPAPER_CREATED:")) {
        return output.split("WALLPAPER_CREATED:")[1].trim();
      }
    } catch (e) {
      print("Error calling Python wallpaper gen: $e");
    }
    return null;
  }

  Future<Map<String, List<String>>> fetchHistory() async {
    // Return local history first
    if (_history.isNotEmpty) return _history;

    // Fallback to Python only on desktop
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      try {
        final result = await PlatformProcess.run('python', [
          'backend/storage_manager.py',
          'get_history'
        ]);
        if (result.stdout.toString().isNotEmpty) {
          final Map<String, dynamic> data = json.decode(result.stdout.toString());
          return data.map((key, value) => MapEntry(key, List<String>.from(value)));
        }
      } catch (e) {
        print("Python history bridge skipped: $e");
      }
    }
    return _history;
  }
}
